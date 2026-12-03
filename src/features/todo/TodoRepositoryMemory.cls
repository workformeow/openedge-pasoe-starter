/*------------------------------------------------------------------------
    File        : features/todo/TodoRepositoryMemory.cls
    Purpose     : ITodoRepository adapter backed by a temp-table.
                  No database needed: used by ABLUnit tests, and handy for
                  running the API before the DB exists (swap it in TodoModule).
                  Data lives only as long as the object.
  ----------------------------------------------------------------------*/

USING Progress.Json.ObjectModel.JsonArray.
USING Progress.Json.ObjectModel.JsonObject.
USING features.todo.ITodoRepository.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS features.todo.TodoRepositoryMemory IMPLEMENTS ITodoRepository:

  DEFINE PRIVATE TEMP-TABLE ttTodo NO-UNDO
    FIELD TodoId    AS CHARACTER
    FIELD TodoTitle AS CHARACTER
    FIELD IsDone    AS LOGICAL
    FIELD CreatedAt AS DATETIME-TZ
    INDEX pkTodo IS PRIMARY UNIQUE TodoId.

  METHOD PUBLIC JsonArray FindAll():
    DEFINE VARIABLE oList AS JsonArray NO-UNDO.

    oList = NEW JsonArray().
    FOR EACH ttTodo BY ttTodo.CreatedAt:
      oList:Add(ToJson(BUFFER ttTodo)).
    END.

    RETURN oList.
  END METHOD.

  METHOD PUBLIC JsonObject FindById(INPUT pcId AS CHARACTER):
    DEFINE VARIABLE oResult AS JsonObject NO-UNDO.

    FIND ttTodo WHERE ttTodo.TodoId = pcId NO-ERROR.
    IF AVAILABLE ttTodo THEN
      oResult = ToJson(BUFFER ttTodo).

    RETURN oResult.
  END METHOD.

  METHOD PUBLIC JsonObject FindByTitle(INPUT pcTitle AS CHARACTER):
    DEFINE VARIABLE oResult AS JsonObject NO-UNDO.

    FIND FIRST ttTodo WHERE ttTodo.TodoTitle = pcTitle NO-ERROR.
    IF AVAILABLE ttTodo THEN
      oResult = ToJson(BUFFER ttTodo).

    RETURN oResult.
  END METHOD.

  METHOD PUBLIC JsonObject AddTodo(INPUT pcTitle AS CHARACTER):
    CREATE ttTodo.
    ASSIGN
      ttTodo.TodoId    = GUID(GENERATE-UUID)
      ttTodo.TodoTitle = pcTitle
      ttTodo.IsDone    = FALSE
      ttTodo.CreatedAt = NOW.

    RETURN ToJson(BUFFER ttTodo).
  END METHOD.

  METHOD PUBLIC JsonObject SetDone(INPUT pcId AS CHARACTER, INPUT plDone AS LOGICAL):
    DEFINE VARIABLE oResult AS JsonObject NO-UNDO.

    FIND ttTodo WHERE ttTodo.TodoId = pcId NO-ERROR.
    IF AVAILABLE ttTodo THEN DO:
      ttTodo.IsDone = plDone.
      oResult = ToJson(BUFFER ttTodo).
    END.

    RETURN oResult.
  END METHOD.

  METHOD PUBLIC LOGICAL RemoveById(INPUT pcId AS CHARACTER):
    FIND ttTodo WHERE ttTodo.TodoId = pcId NO-ERROR.
    IF NOT AVAILABLE ttTodo THEN
      RETURN FALSE.

    DELETE ttTodo.
    RETURN TRUE.
  END METHOD.

  METHOD PRIVATE JsonObject ToJson(BUFFER pbTodo FOR ttTodo):
    DEFINE VARIABLE oTodo AS JsonObject NO-UNDO.

    oTodo = NEW JsonObject().
    oTodo:Add("id",        pbTodo.TodoId).
    oTodo:Add("title",     pbTodo.TodoTitle).
    oTodo:Add("done",      pbTodo.IsDone).
    oTodo:Add("createdAt", pbTodo.CreatedAt).

    RETURN oTodo.
  END METHOD.

END CLASS.
