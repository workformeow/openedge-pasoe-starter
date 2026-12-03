/*------------------------------------------------------------------------
    File        : db/load-schema.p
    Purpose     : Load schema.df into the connected database.
                  Run from the db/ folder (create-db scripts do this).
  ----------------------------------------------------------------------*/

RUN prodict/load_df.p (INPUT "schema.df").

QUIT.
