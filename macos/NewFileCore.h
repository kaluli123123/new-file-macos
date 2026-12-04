#include <stdbool.h>
#include <stddef.h>

// Static, NUL-terminated preset extension; NULL marks the end of the presets.
const char *new_file_extension(size_t index);
bool new_file_name_is_valid(const char *filename);
bool new_file_suffix_is_valid(const char *extension);
// Zero on success, otherwise a POSIX error; the caller keeps ownership of the descriptor.
int new_file_create(int directory_fd, const char *filename);
