/*------------------------------------------------------------------------
    File        : core/http/BaseHandler.cls
    Purpose     : Base class for every handler. Plays the role of
                  - createResponse()  -> CreateResponse / SendSuccess
                  - errorHandler      -> the CATCH blocks in HandleRequest
                  - validateRequest   -> GetJsonBody / GetUuidParam helpers

    Response shape (same as the Node starter):
      { "message": "...", "timestamp": "ISO-8601", "data": ... , "code"?: "..." }
  ----------------------------------------------------------------------*/

USING OpenEdge.Web.IWebRequest.
USING OpenEdge.Web.WebHandler.
USING OpenEdge.Web.WebResponse.
USING OpenEdge.Web.WebResponseWriter.
USING Progress.Json.ObjectModel.JsonArray.
USING Progress.Json.ObjectModel.JsonConstruct.
USING Progress.Json.ObjectModel.JsonObject.
USING shared.HttpStatus.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS core.http.BaseHandler INHERITS WebHandler ABSTRACT:

  /*----------------------------------------------------------------------
    The one place errors become responses. Every HandleGet/Post/... runs
    inside SUPER:HandleRequest(), so anything they throw lands here.
  ----------------------------------------------------------------------*/
  METHOD OVERRIDE PUBLIC INTEGER HandleRequest():
    RETURN SUPER:HandleRequest().

    CATCH eApi AS core.error.ApiError:
      LOG-MANAGER:WRITE-MESSAGE(SUBSTITUTE("&1 &2", eApi:StatusCode, eApi:GetMessage(1)), "APP-WARN").
      RETURN SendError(eApi:StatusCode, eApi:GetMessage(1), eApi:ErrorCode).
    END CATCH.

    CATCH eAny AS Progress.Lang.Error:
      /* Log the real message + stack, answer a generic 500 */
      LOG-MANAGER:WRITE-MESSAGE(SUBSTITUTE("500 &1", eAny:GetMessage(1)), "APP-ERROR").
      IF eAny:CallStack <> ? THEN
        LOG-MANAGER:WRITE-MESSAGE(eAny:CallStack, "APP-ERROR").
      RETURN SendError(HttpStatus:InternalServerError, "Internal server error", "").
    END CATCH.
  END METHOD.

  /*---------------------------- responses ------------------------------*/

  METHOD PROTECTED JsonObject CreateResponse(INPUT pcMessage AS CHARACTER):
    DEFINE VARIABLE oBody AS JsonObject NO-UNDO.

    oBody = NEW JsonObject().
    oBody:Add("message",   pcMessage).
    oBody:Add("timestamp", ISO-DATE(NOW)).
    RETURN oBody.
  END METHOD.

  METHOD PROTECTED INTEGER SendSuccess(INPUT piStatus  AS INTEGER,
                                       INPUT pcMessage AS CHARACTER,
                                       INPUT poData    AS JsonConstruct):
    DEFINE VARIABLE oBody AS JsonObject NO-UNDO.

    oBody = CreateResponse(pcMessage).

    IF VALID-OBJECT(poData) THEN DO:
      IF TYPE-OF(poData, JsonArray) THEN
        oBody:Add("data", CAST(poData, JsonArray)).
      ELSE
        oBody:Add("data", CAST(poData, JsonObject)).
    END.

    RETURN WriteJson(piStatus, oBody).
  END METHOD.

  /* Success without data, e.g. after DELETE */
  METHOD PROTECTED INTEGER SendSuccess(INPUT piStatus  AS INTEGER,
                                       INPUT pcMessage AS CHARACTER):
    DEFINE VARIABLE oNoData AS JsonConstruct NO-UNDO.
    RETURN SendSuccess(piStatus, pcMessage, oNoData).
  END METHOD.

  METHOD PROTECTED INTEGER SendError(INPUT piStatus  AS INTEGER,
                                     INPUT pcMessage AS CHARACTER,
                                     INPUT pcCode    AS CHARACTER):
    DEFINE VARIABLE oBody AS JsonObject NO-UNDO.

    oBody = CreateResponse(pcMessage).
    IF pcCode > "" THEN
      oBody:Add("code", pcCode).

    RETURN WriteJson(piStatus, oBody).
  END METHOD.

  METHOD PRIVATE INTEGER WriteJson(INPUT piStatus AS INTEGER, INPUT poBody AS JsonObject):
    DEFINE VARIABLE oResponse AS WebResponse       NO-UNDO.
    DEFINE VARIABLE oWriter   AS WebResponseWriter NO-UNDO.

    oResponse = NEW WebResponse().
    oResponse:StatusCode  = piStatus.
    oResponse:ContentType = "application/json".
    oResponse:Entity      = poBody.

    oWriter = NEW WebResponseWriter(oResponse).
    oWriter:Open().
    oWriter:Close().

    RETURN 0.
  END METHOD.

  /*---------------------------- request helpers ------------------------*/

  /* Body must be a JSON object, otherwise 400 */
  METHOD PROTECTED JsonObject GetJsonBody(INPUT poRequest AS IWebRequest):
    IF NOT VALID-OBJECT(poRequest:Entity) THEN
      UNDO, THROW NEW core.error.BadRequestError("Request body must be a JSON object").

    IF NOT TYPE-OF(poRequest:Entity, JsonObject) THEN
      UNDO, THROW NEW core.error.BadRequestError("Request body must be a JSON object").

    RETURN CAST(poRequest:Entity, JsonObject).
  END METHOD.

  /* Path parameter that must look like a UUID, otherwise 422 */
  METHOD PROTECTED CHARACTER GetUuidParam(INPUT poRequest AS IWebRequest, INPUT pcName AS CHARACTER):
    DEFINE VARIABLE cValue AS CHARACTER NO-UNDO.

    cValue = poRequest:GetPathParameter(pcName).

    IF cValue = ? OR LENGTH(cValue) <> 36 OR NUM-ENTRIES(cValue, "-") <> 5 THEN
      UNDO, THROW NEW core.error.ValidationError(SUBSTITUTE("&1 must be a UUID", pcName)).

    RETURN cValue.
  END METHOD.

  /*---------------------------- required by WebHandler -----------------*/

  METHOD OVERRIDE PROTECTED INTEGER HandleNotAllowedMethod(INPUT poRequest AS IWebRequest):
    RETURN SendError(HttpStatus:MethodNotAllowed, "Method not allowed", "").
  END METHOD.

  METHOD OVERRIDE PROTECTED INTEGER HandleNotImplemented(INPUT poRequest AS IWebRequest):
    RETURN SendError(HttpStatus:NotImplemented, "Not implemented", "").
  END METHOD.

END CLASS.
