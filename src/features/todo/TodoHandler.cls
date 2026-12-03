/*------------------------------------------------------------------------
    File        : features/todo/TodoHandler.cls
    Purpose     : Controller for
                    GET    /todos
                    POST   /todos
                    GET    /todos/{id}
                    DELETE /todos/{id}
                  Reads/validates the request, calls TodoService, sends JSON.
  ----------------------------------------------------------------------*/

USING OpenEdge.Web.IWebRequest.
USING Progress.Json.ObjectModel.JsonDataType.
USING Progress.Json.ObjectModel.JsonObject.
USING core.error.ValidationError.
USING core.http.BaseHandler.
USING features.todo.TodoModule.
USING features.todo.TodoService.
USING shared.HttpStatus.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS features.todo.TodoHandler INHERITS BaseHandler:

  DEFINE PRIVATE VARIABLE oService AS TodoService NO-UNDO.

  CONSTRUCTOR PUBLIC TodoHandler():
    oService = TodoModule:CreateService().
  END CONSTRUCTOR.

  /* GET /todos  and  GET /todos/{id} */
  METHOD OVERRIDE PROTECTED INTEGER HandleGet(INPUT poRequest AS IWebRequest):
    DEFINE VARIABLE cId AS CHARACTER NO-UNDO.

    cId = poRequest:GetPathParameter("id").

    IF cId = "" OR cId = ? THEN
      RETURN SendSuccess(HttpStatus:Success, "Todos retrieved", oService:ListTodos()).

    RETURN SendSuccess(HttpStatus:Success, "Todo retrieved",
                       oService:GetById(GetUuidParam(poRequest, "id"))).
  END METHOD.

  /* POST /todos   body: { "title": "..." } */
  METHOD OVERRIDE PROTECTED INTEGER HandlePost(INPUT poRequest AS IWebRequest):
    DEFINE VARIABLE cTitle AS CHARACTER NO-UNDO.

    cTitle = ReadTitle(GetJsonBody(poRequest)).

    RETURN SendSuccess(HttpStatus:Created, "Todo created", oService:CreateTodo(cTitle)).
  END METHOD.

  /* DELETE /todos/{id} */
  METHOD OVERRIDE PROTECTED INTEGER HandleDelete(INPUT poRequest AS IWebRequest):
    oService:RemoveTodo(GetUuidParam(poRequest, "id")).
    RETURN SendSuccess(HttpStatus:Success, "Todo deleted").
  END METHOD.

  /* Request validation for the body (the Zod schema in the Node starter) */
  METHOD PRIVATE CHARACTER ReadTitle(INPUT poBody AS JsonObject):
    DEFINE VARIABLE cTitle AS CHARACTER NO-UNDO.

    IF NOT poBody:Has("title") THEN
      UNDO, THROW NEW ValidationError("title is required").

    IF poBody:GetType("title") <> JsonDataType:STRING THEN
      UNDO, THROW NEW ValidationError("title must be a string").

    cTitle = TRIM(poBody:GetCharacter("title")).

    IF cTitle = "" THEN
      UNDO, THROW NEW ValidationError("title must not be blank").

    IF LENGTH(cTitle) > 200 THEN
      UNDO, THROW NEW ValidationError("title must be at most 200 characters").

    RETURN cTitle.
  END METHOD.

END CLASS.
