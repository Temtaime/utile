module utile.db;

import std;
import utile.except;

public import utile.mem : Blob;

abstract class Db
{
	abstract void begin();
	abstract void end();
	abstract void rollback();
}

struct Transaction
{
	this(Db db)
	{
		_tr_db = db;
		_tr_db.begin;
	}

	~this()
	{
		if (_tr_db)
		{
			_tr_db.rollback;
		}
	}

	void commit()
	{
		_tr_db.end;
		_tr_db = null;
	}

private:
	Db _tr_db;
}

package:

mixin template DbBase()
{
	template query(T...)
	{
		auto query(A...)(string sql, A args)
		{
			auto stmt = prepare(sql);
			bind(stmt, args);

			static if (T.length)
			{
				return process!T(stmt);
			}
			else
			{
				process(stmt);
				auto self = this;

				struct S
				{
					auto id() => self.lastId(stmt);
					auto affected() => self.affected(stmt);
				}

				return S();
			}
		}
	}

	template queryOne(T...)
	{
		auto queryOne(A...)(string sql, A args)
		{
			auto res = query!T(sql, args);
			res.empty && throwError(`query returned no rows`);

			auto e = res.front;

			res.popFront;
			res.empty || throwError(`query returned multiple rows`);

			return e;
		}
	}
}
