#pragma once

#include <stdint.h>
#include <stdio.h>

#include "msgpuck.h"
#include "tt_ulid.h"
#include "mp_extension_types.h"

#if defined(__cplusplus)
extern "C" {
#endif

enum {ULID_PACKED_LEN = sizeof(struct tt_ulid)};

/**
 * @brief Return the number of bytes an encoded ulid value takes.
 */
uint32_t
mp_sizeof_ulid(void);

char *
mp_encode_ulid(char *data, const struct tt_ulid *ulid);

struct tt_ulid *
mp_decode_ulid(const char **data, struct tt_ulid *ulid);

struct tt_ulid *
ulid_unpack(const char **data, uint32_t len, struct tt_ulid *ulid);

int
mp_snprint_ulid(char *buf, int size, const char **data, uint32_t len);

int
mp_fprint_ulid(FILE *file, const char **data, uint32_t len);

static inline int
mp_validate_ulid(const char *data, uint32_t len)
{
	struct tt_ulid ulid;
	return ulid_unpack(&data, len, &ulid) == NULL;
}

#if defined(__cplusplus)
} /* extern "C" */
#endif
