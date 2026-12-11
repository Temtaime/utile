import utile.zstd;

unittest
{
	string source = `zstd round trip`;
	auto compressed = Zstd.compress(source);
	assert(cast(string) Zstd.decompress(compressed) == source);
	assert(Zstd.decompress(Zstd.compress(null)).length == 0);
}
