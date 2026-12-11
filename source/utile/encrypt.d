module utile.encrypt;
import std;
import utile.mem;

struct RC4
{
	this(string key)
	{
		this(key.representation);
	}

	this(Blob key)
	{
		foreach (i, ref v; _S)
			v = cast(ubyte)i;

		uint j;
		foreach (i, ref v; _S)
		{
			j += v + key[i % $];
			j %= N;
			swap(_S[j], v);
		}
	}

	void process(Bytes data)
	{
		uint j;
		ubyte[N] S = _S;

		foreach (i, ref v; data)
		{
			auto r = &S[(i + 1) % N];
			auto q = &S[(j += *r) %= N];

			swap(*r, *q);
			v ^= S[(*r + *q) % N];
		}
	}

private:
	enum N = 256;
	ubyte[N] _S;
}


