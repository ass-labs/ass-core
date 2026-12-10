#ifndef __UTILS_GENERAL_H__
#define __UTILS_GENERAL_H__

#define concat_(a, b) a##b
#define concat(a, b) concat_(a, b)

#if defined(__MINGW32__)
#define PRINTF_FMT(fmt_idx, args_idx)                                          \
    __attribute__((format(gnu_printf, fmt_idx, args_idx)))
#elif defined(__GNUC__) || defined(__clang__)
#define PRINTF_FMT(fmt_idx, args_idx)                                          \
    __attribute__((format(printf, fmt_idx, args_idx)))
#else
#define PRINTF_FMT(fmt_idx, args_idx)
#endif

#endif
