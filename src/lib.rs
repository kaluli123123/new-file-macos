use std::ffi::{c_char, c_int, CStr};
use std::io;
use std::os::fd::{FromRawFd, OwnedFd};
use std::ptr;

const EXTENSIONS: [&CStr; 6] = [c"txt", c"md", c"json", c"html", c"css", c"js"];
const EINVAL: c_int = 22;
const EIO: c_int = 5;

// Darwin SDK <sys/fcntl.h>; this library is built only for macOS.
const CREATE_EXCLUSIVE: c_int = 0x0001 | 0x0200 | 0x0800 | 0x0100_0000; // WRONLY | CREAT | EXCL | CLOEXEC

extern "C" {
    fn openat(dirfd: c_int, path: *const c_char, oflag: c_int, ...) -> c_int;
}

#[no_mangle]
pub extern "C" fn new_file_extension(index: usize) -> *const c_char {
    EXTENSIONS
        .get(index)
        .map_or(ptr::null(), |extension| extension.as_ptr())
}

/// # Safety
/// A nonnull `filename` must point to a live, NUL-terminated string.
#[no_mangle]
pub unsafe extern "C" fn new_file_name_is_valid(filename: *const c_char) -> bool {
    !filename.is_null() && valid_name(unsafe { CStr::from_ptr(filename) })
}

/// # Safety
/// A nonnull `extension` must point to a live, NUL-terminated string.
#[no_mangle]
pub unsafe extern "C" fn new_file_suffix_is_valid(extension: *const c_char) -> bool {
    !extension.is_null()
        && unsafe { CStr::from_ptr(extension) }
            .to_bytes()
            .split(|&byte| byte == b'.')
            .all(valid_extension_part)
}

/// # Safety
/// A nonnull `filename` must point to a live, NUL-terminated string.
/// `directory_fd` must remain open for this call.
#[no_mangle]
pub unsafe extern "C" fn new_file_create(directory_fd: c_int, filename: *const c_char) -> c_int {
    if directory_fd < 0 || filename.is_null() || !valid_name(unsafe { CStr::from_ptr(filename) }) {
        return EINVAL;
    }
    let fd = unsafe { openat(directory_fd, filename, CREATE_EXCLUSIVE, 0o666 as c_int) };
    if fd < 0 {
        return io::Error::last_os_error().raw_os_error().unwrap_or(EIO);
    }
    drop(unsafe { OwnedFd::from_raw_fd(fd) });
    0
}

fn valid_name(name: &CStr) -> bool {
    let Some((stem, extension)) = name.to_str().ok().and_then(|name| name.rsplit_once('.')) else {
        return false;
    };
    !matches!(stem.trim(), "" | "." | "..")
        && !stem.chars().any(|c| c == '/' || c == ':' || c.is_control())
        && valid_extension_part(extension.as_bytes())
}

fn valid_extension_part(part: &[u8]) -> bool {
    !part.is_empty()
        && part
            .iter()
            .all(|&byte| byte.is_ascii_alphanumeric() || matches!(byte, b'-' | b'_'))
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::ffi::CString;
    use std::fs;
    use std::os::fd::AsRawFd;
    use std::path::{Path, PathBuf};
    use std::sync::atomic::{AtomicUsize, Ordering};

    struct TestDir(PathBuf);

    impl TestDir {
        fn new() -> Self {
            static NEXT: AtomicUsize = AtomicUsize::new(0);
            loop {
                let path = std::env::temp_dir().join(format!(
                    "new file 测试 {} {}",
                    std::process::id(),
                    NEXT.fetch_add(1, Ordering::Relaxed)
                ));
                match fs::create_dir(&path) {
                    Ok(()) => return Self(path),
                    Err(error) if error.kind() == io::ErrorKind::AlreadyExists => continue,
                    Err(error) => panic!("test directory: {error}"),
                }
            }
        }
    }

    impl Drop for TestDir {
        fn drop(&mut self) {
            fs::remove_dir_all(&self.0).unwrap();
        }
    }

    fn create_at(path: &Path, filename: &str) -> c_int {
        let directory = match fs::File::open(path) {
            Ok(file) => file,
            Err(error) => return error.raw_os_error().unwrap_or(EIO),
        };
        let filename = CString::new(filename).unwrap();
        unsafe { new_file_create(directory.as_raw_fd(), filename.as_ptr()) }
    }

    #[test]
    fn creates_exactly_six_empty_file_types_in_a_path_with_spaces_and_unicode() {
        let dir = TestDir::new();
        for (index, extension) in ["txt", "md", "json", "html", "css", "js"]
            .iter()
            .enumerate()
        {
            let expected = format!("项目 说明.{extension}");
            let name = new_file_extension(index);
            assert!(!name.is_null());
            let menu_extension = unsafe { CStr::from_ptr(name) };
            assert_eq!(menu_extension.to_bytes(), extension.as_bytes());
            assert_eq!(create_at(&dir.0, &expected), 0);
            assert_eq!(fs::metadata(dir.0.join(expected)).unwrap().len(), 0);
        }
        assert!(new_file_extension(6).is_null());
        assert_eq!(fs::read_dir(&dir.0).unwrap().count(), 6);
    }

    #[test]
    fn does_not_overwrite_existing_files_or_follow_dangling_symlinks() {
        let dir = TestDir::new();
        let existing = dir.0.join("New File.txt");
        fs::write(&existing, b"keep me").unwrap();
        let absent = dir.0.join("absent");
        std::os::unix::fs::symlink(&absent, dir.0.join("New File.md")).unwrap();

        for filename in ["New File.txt", "New File.md"] {
            assert_eq!(
                io::Error::from_raw_os_error(create_at(&dir.0, filename)).kind(),
                io::ErrorKind::AlreadyExists
            );
        }
        assert_eq!(fs::read(existing).unwrap(), b"keep me");
        assert!(!absent.exists());
    }

    #[test]
    fn accepts_custom_extensions_but_rejects_empty_or_unsafe_parts() {
        let dir = TestDir::new();
        for (index, extension) in [c"py", c"PY", c"tar.gz", c"my_format-1"]
            .into_iter()
            .enumerate()
        {
            assert!(unsafe { new_file_suffix_is_valid(extension.as_ptr()) });
            let filename = format!("Custom {index}.{}", extension.to_str().unwrap());
            assert_eq!(create_at(&dir.0, &filename), 0);
            assert!(dir.0.join(filename).is_file());
        }
        for extension in [
            c"", c".py", c"tar..gz", c"tar.", c"a/b", c"a:b", c"a b", c"a\nb",
        ] {
            assert!(!unsafe { new_file_suffix_is_valid(extension.as_ptr()) });
        }
    }

    #[test]
    fn invalid_type_or_destination_leaves_no_file() {
        let dir = TestDir::new();
        for filename in [
            ".txt",
            " .txt",
            "..txt",
            "...txt",
            "../escape.txt",
            "/absolute.txt",
            "nested/file.txt",
            "no:colon.txt",
            "line\nbreak.txt",
            "missing-extension.",
            "invalid.a b",
        ] {
            let c_name = CString::new(filename).unwrap();
            assert!(
                !unsafe { new_file_name_is_valid(c_name.as_ptr()) },
                "{filename:?}"
            );
            assert_eq!(create_at(&dir.0, filename), EINVAL, "{filename:?}");
        }
        let directory = fs::File::open(&dir.0).unwrap();
        assert_eq!(
            unsafe { new_file_create(directory.as_raw_fd(), ptr::null()) },
            EINVAL
        );
        assert_eq!(
            unsafe { new_file_create(-1, c"New File.txt".as_ptr()) },
            EINVAL
        );
        assert_eq!(
            io::Error::from_raw_os_error(create_at(&dir.0.join("missing"), "New File.txt")).kind(),
            io::ErrorKind::NotFound
        );
        assert_eq!(fs::read_dir(&dir.0).unwrap().count(), 0);
    }

    #[test]
    fn an_open_directory_descriptor_cannot_be_redirected_to_a_replacement() {
        let dir = TestDir::new();
        let target = dir.0.join("target");
        let renamed = dir.0.join("renamed");
        fs::create_dir(&target).unwrap();
        let directory = fs::File::open(&target).unwrap();
        fs::rename(&target, &renamed).unwrap();
        fs::create_dir(&target).unwrap();
        assert_eq!(
            unsafe { new_file_create(directory.as_raw_fd(), c"New File.txt".as_ptr()) },
            0
        );
        assert!(renamed.join("New File.txt").is_file());
        assert!(!target.join("New File.txt").exists());
    }

    #[test]
    fn denied_write_leaves_no_file() {
        use std::os::unix::fs::PermissionsExt;

        let dir = TestDir::new();
        let locked = dir.0.join("read only");
        fs::create_dir(&locked).unwrap();
        fs::set_permissions(&locked, fs::Permissions::from_mode(0o500)).unwrap();
        let result = create_at(&locked, "New File.txt");
        fs::set_permissions(&locked, fs::Permissions::from_mode(0o700)).unwrap();
        assert_eq!(
            io::Error::from_raw_os_error(result).kind(),
            io::ErrorKind::PermissionDenied
        );
        assert_eq!(fs::read_dir(locked).unwrap().count(), 0);
    }
}
