module utile.time.meter;

import core.time;
import std.format;
import utile.log, utile.time;

struct TimeMeter
{
	static init() nothrow => TimeMeter(MonoTime.currTime);

	this(MonoTime start) nothrow
	{
		_start = start;
	}

	this(A...)(string fmt, A args)
	{
		static if (A.length)
		{
			_msg = format(fmt, args);
		}
		else
		{
			_msg = fmt;
		}

		_start = MonoTime.currTime;
	}

	auto elapsed() nothrow => MonoTime.currTime - _start;

	void reset() nothrow
	{
		_start = MonoTime.currTime;
	}

	~this()
	{
		if (_msg)
		{
			logger.msg!`%s : %u ms`(_msg, elapsed.toMsecs);
		}
	}

private:
	string _msg;
	MonoTime _start;
}
