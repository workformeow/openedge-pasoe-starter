/*------------------------------------------------------------------------
    File        : features/todo/TodoRepository.cls
    Purpose     : ITodoRepository adapter for the OpenEdge database "app"
                  (table Todo, see db/schema.df).
                  Compiling this class needs the "app" database connected.
  ----------------------------------------------------------------------*/

USING Progress.Json.ObjectModel.JsonArray.
USING Progress.Json.ObjectModel.JsonObject.
USING features.todo.ITodoRepository.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS features.todo.TodoRepository IMPLEMENTS ITodoRepository:

  METHOD PUBLIC JsonArray FindAll():
    DEFINE VARIABLE oList AS JsonArray NO-UNDO.
    DEFINE BUFFER bTodo FOR Todo.

    oList = NEW JsonArray().
    FOR EACH bTodo NO-LOCK BY bTodo.CreatedAt:
      oList:Add(ToJson(BUFFER bTodo)).
    END.

    RETURN oList.
  END METHOD.

  METHOD PUBLIC JsonObject FindById(INPUT pcId AS CHARACTER):
    DEFINE VARIABLE oResult AS JsonObject NO-UNDO.
    DEFINE BUFFER bTodo FOR Todo.

    FIND bTodo NO-LOCK WHERE bTodo.TodoId = pcId NO-ERROR.
    IF AVAILABLE bTodo THEN
      oResult = ToJson(BUFFER bTodo).

    RETURN oResult.
  END METHOD.

  METHOD PUBLIC JsonObject FindByTitle(INPUT pcTitle AS CHARACTER):
    DEFINE VARIABLE oResult AS JsonObject NO-UNDO.
    DEFINE BUFFER bTodo FOR Todo.

    FIND FIRST bTodo NO-LOCK WHERE bTodo.TodoTitle = pcTitle NO-ERROR.
    IF AVAILABLE bTodo THEN
      oResult = ToJson(BUFFER bTodo).

    RETURN oResult.
  END METHOD.

  METHOD PUBLIC JsonObject AddTodo(INPUT pcTitle AS CHARACTER):
    DEFINE VARIABLE oResult AS JsonObject NO-UNDO.
    DEFINE BUFFER bTodo FOR Todo.

    DO TRANSACTION:
      CREATE bTodo.
      ASSIGN
        bTodo.TodoId    = GUID(GENERATE-UUID)
        bTodo.TodoTitle = pcTitle
        bTodo.IsDone    = FALSE
        bTodo.CreatedAt = NOW.
      oResult = ToJson(BUFFER bTodo).
    END.

    RETURN oResult.
  END METHOD.

  METHOD PUBLIC JsonObject SetDone(INPUT pcId AS CHARACTER, INPUT plDone AS LOGICAL):
    DEFINE VARIABLE oResult AS JsonObject NO-UNDO.
    DEFINE BUFFER bTodo FOR Todo.

    DO TRANSACTION:
      FIND bTodo EXCLUSIVE-LOCK WHERE bTodo.TodoId = pcId NO-ERROR.
      IF AVAILABLE bTodo THEN DO:
        bTodo.IsDone = plDone.
        oResult = ToJson(BUFFER bTodo).
      END.
    END.

    RETURN oResult.
  END METHOD.

  METHOD PUBLIC LOGICAL RemoveById(INPUT pcId AS CHARACTER):
    DEFINE VARIABLE lRemoved AS LOGICAL NO-UNDO.
    DEFINE BUFFER bTodo FOR Todo.

    DO TRANSACTION:
      FIND bTodo EXCLUSIVE-LOCK WHERE bTodo.TodoId = pcId NO-ERROR.
      IF AVAILABLE bTodo THEN DO:
        DELETE bTodo.
        lRemoved = TRUE.
      END.
    END.

    RETURN lRemoved.
  END METHOD.

  /* DB row -> API shape (like mapTodo in todo.repository.ts) */
  METHOD PRIVATE JsonObject ToJson(BUFFER pbTodo FOR Todo):
    DEFINE VARIABLE oTodo AS JsonObject NO-UNDO.

    oTodo = NEW JsonObject().
    oTodo:Add("id",        pbTodo.TodoId).
    oTodo:Add("title",     pbTodo.TodoTitle).
    oTodo:Add("done",      pbTodo.IsDone).
    oTodo:Add("createdAt", pbTodo.CreatedAt).

    RETURN oTodo.
  END METHOD.

END CLASS.
