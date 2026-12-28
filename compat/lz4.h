/* Minimal LZ4 declaration fallback when liblz4-dev headers are absent.
 * Only the symbol KDU uses is declared; link against system liblz4. */
#ifndef KDU_COMPAT_LZ4_H
#define KDU_COMPAT_LZ4_H
#ifdef __cplusplus
extern "C" {
#endif
int LZ4_decompress_safe(const char *src, char *dst, int srcSize, int dstCapacity);
#ifdef __cplusplus
}
#endif
#endif
