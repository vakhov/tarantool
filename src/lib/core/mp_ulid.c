#include "mp_ulid.h"

#include <string.h>
#include <stdio.h>

inline uint32_t
mp_sizeof_ulid(void)
{
	return mp_sizeof_ext(ULID_PACKED_LEN);
}

static inline char *
ulid_pack(char *data, const struct tt_ulid *ulid)
{
	memcpy(data, ulid->bytes, ULID_LEN);
	return data + ULID_LEN;
}

struct tt_ulid *
ulid_unpack(const char **data, uint32_t len, struct tt_ulid *ulid)
{
	if (len != ULID_LEN)
		return NULL;
	memcpy(ulid->bytes, *data, ULID_LEN);
	*data += ULID_LEN;
	return ulid;
}

struct tt_ulid *
mp_decode_ulid(const char **data, struct tt_ulid *ulid)
{
	if (mp_typeof(**data) != MP_EXT)
		return NULL;

	int8_t type;
	const char *svp = *data;

	uint32_t len = mp_decode_extl(data, &type);
	if (type != MP_ULID || ulid_unpack(data, len, ulid) == NULL) {
		*data = svp;
		return NULL;
	}
	return ulid;
}

char *
mp_encode_ulid(char *data, const struct tt_ulid *ulid)
{
	data = mp_encode_extl(data, MP_ULID, ULID_LEN);
	return ulid_pack(data, ulid);
}

int
mp_snprint_ulid(char *buf, int size, const char **data, uint32_t len)
{
	struct tt_ulid ulid;
	if (ulid_unpack(data, len, &ulid) == NULL)
		return -1;
	return snprintf(buf, size, "%s", tt_ulid_str(&ulid));
}

int
mp_fprint_ulid(FILE *file, const char **data, uint32_t len)
{
	struct tt_ulid ulid;
	if (ulid_unpack(data, len, &ulid) == NULL)
		return -1;
	return fprintf(file, "%s", tt_ulid_str(&ulid));
}
