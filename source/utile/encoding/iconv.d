module utile.encoding.iconv;

import std;
import core.stdc.errno;
import utile.except;

version (Windows)
{
}
else:

string convert(string s, string from, string to)
{
	auto cd = iconv_open(to.toStringz, from.toStringz);

	if (cd == cast(iconv_t)-1)
	{
		throwError!`iconv does not support %s -> %s`(from, to);
	}

	scope (exit)
	{
		iconv_close(cd);
	}

	auto src = s.ptr;
	size_t _in = s.length;

	string r;
	char[2048] tmp = void;

	while (_in)
	{
		auto dst = tmp.ptr;
		size_t _out = tmp.length;

		size_t res = iconv(cd, cast(char**)&src, &_in, &dst, &_out);

		if (res == size_t.max && errno != E2BIG)
		{
			throwError!`conversion error`;
		}

		r ~= tmp[0 .. $ - _out];
	}

	return r;
}

alias iconv_t = void*;

extern (C):

iconv_t iconv_open(const(char)*, const(char)*);
size_t iconv(iconv_t, char**, size_t*, char**, size_t*);
int iconv_close(iconv_t);
