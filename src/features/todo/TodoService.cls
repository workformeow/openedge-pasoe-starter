/*------------------------------------------------------------------------
    File        : features/todo/TodoService.cls
    Purpose     : Business rules. Knows nothing about HTTP or the database:
                  it throws ApiError subclasses and talks to ITodoRepository.
  ----------------------------------------------------------------------*/

USING Progress.Json.ObjectModel.JsonArray.
USING Progress.Json.ObjectModel.JsonObject.
USING core.error.ConflictError.
USING core.error.NotFoundError.
USING features.todo.ITodoRepository.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS features.todo.TodoService:

  DEFINE PRIVATE VARIABLE oRepo AS ITodoRepository NO-UNDO.

  CONSTRUCTOR PUBLIC TodoService(INPUT poRepo AS ITodoRepository):
    oRepo = poRepo.
  END CONSTRUCTOR.

  METHOD PUBLIC JsonArray ListTodos():
    RETURN oRepo:FindAll().
  END METHOD.

  METHOD PUBLIC JsonObject GetById(INPUT pcId AS CHARACTER):
    DEFINE VARIABLE oTodo AS JsonObject NO-UNDO.

    oTodo = oRepo:FindById(pcId).
    IF NOT VALID-OBJECT(oTodo) THEN
      UNDO, THROW NEW NotFoundError("Todo").

    RETURN oTodo.
  END METHOD.

  METHOD PUBLIC JsonObject CreateTodo(INPUT pcTitle AS CHARACTER):
    IF VALID-OBJECT(oRepo:FindByTitle(pcTitle)) THEN
      UNDO, THROW NEW ConflictError("Todo title already exists").

    RETURN oRepo:AddTodo(pcTitle).
  END METHOD.

  METHOD PUBLIC JsonObject Toggle(INPUT pcId AS CHARACTER):
    DEFINE VARIABLE oTodo    AS JsonObject NO-UNDO.
    DEFINE VARIABLE oUpdated AS JsonObject NO-UNDO.

    oTodo = GetById(pcId).   /* needs the current "done" to flip it */
    oUpdated = oRepo:SetDone(pcId, NOT oTodo:GetLogical("done")).
    IF NOT VALID-OBJECT(oUpdated) THEN
      UNDO, THROW NEW NotFoundError("Todo").

    RETURN oUpdated.
  END METHOD.

  METHOD PUBLIC VOID RemoveTodo(INPUT pcId AS CHARACTER):
    IF NOT oRepo:RemoveById(pcId) THEN
      UNDO, THROW NEW NotFoundError("Todo").
  END METHOD.

END CLASS.
