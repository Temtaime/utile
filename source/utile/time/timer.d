module utile.time.timer;

import std.datetime;
import utile.time.meter;

struct Timer
{
	@disable this();

nothrow:
	this(Duration delay)
	{
		_delay = delay;
		_meter = TimeMeter.init;
	}

	bool peek() => _meter.elapsed >= _delay;

	bool isFired()
	{
		if (peek)
		{
			reset;
			return true;
		}

		return false;
	}

	void reset()
	{
		_meter.reset;
	}

private:
	TimeMeter _meter;
	Duration _delay;
}

struct TimerFunc
{
	@disable this();

	nothrow
	{
		this(Duration delay, void delegate() func, bool once = true)
		{
			_func = func;
			_once = once;

			_tm = Timer(delay);
		}

		void stop()
		{
			_func = null;
		}

		void reset() => _tm.reset;
		const isActive() @property => !!_func;
	}

	void check()
	{
		if (_func && _tm.isFired)
		{
			_func();

			if (_once)
			{
				_func = null;
			}
		}
	}

private:
	void delegate() _func;
	Timer _tm;
	bool _once;
}
