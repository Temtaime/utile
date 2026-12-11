module utile.zstd;

import zstd_c;
import std.array;
import utile.except, utile.mem;

enum ZSTD_MAX_LEVEL = 22;

struct Zstd
{
	static Bytes compress(in void[] source, int level = ZSTD_MAX_LEVEL)
	{
		auto bound = ZSTD_compressBound(source.length);
		checkError(bound, `could not calculate Zstd compressed size`);

		auto data = uninitializedArray!Bytes(bound);
		auto size = ZSTD_compress(data.ptr, data.length, source.ptr, source.length, level);

		checkError(size, `could not compress Zstd data`);
		return data[0 .. size];
	}

	static Bytes decompress(in void[] source)
	{
		auto size = ZSTD_getFrameContentSize(source.ptr, source.length);

		if (size == ZSTD_CONTENTSIZE_UNKNOWN || size == ZSTD_CONTENTSIZE_ERROR || size > size_t.max)
		{
			throwError!`could not determine Zstd decompressed size`;
		}

		auto data = uninitializedArray!Bytes(cast(size_t)size);
		auto result = ZSTD_decompress(data.ptr, data.length, source.ptr, source.length);

		checkError(result, `could not decompress Zstd data`);
		result == data.length || throwError!`unexpected Zstd decompressed size`;

		return data;
	}

private:
	static void checkError(size_t code, string msg)
	{
		ZSTD_isError(code) && throwError(msg);
	}
}
