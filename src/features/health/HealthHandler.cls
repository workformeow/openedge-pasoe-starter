/*------------------------------------------------------------------------
    File        : features/health/HealthHandler.cls
    Route       : GET /health
  ----------------------------------------------------------------------*/

USING OpenEdge.Web.IWebRequest.
USING Progress.Json.ObjectModel.JsonObject.
USING core.http.BaseHandler.
USING shared.HttpStatus.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS features.health.HealthHandler INHERITS BaseHandler:

  METHOD OVERRIDE PROTECTED INTEGER HandleGet(INPUT poRequest AS IWebRequest):
    DEFINE VARIABLE oData AS JsonObject NO-UNDO.

    oData = NEW JsonObject().
    oData:Add("status",   "ok").
    oData:Add("database", CONNECTED("app")).

    RETURN SendSuccess(HttpStatus:Success, "Service is healthy", oData).
  END METHOD.

END CLASS.
