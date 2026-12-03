/*------------------------------------------------------------------------
    File        : shared/HttpStatus.cls
    Purpose     : HTTP status codes used across the app (like http-status.const.ts)
  ----------------------------------------------------------------------*/

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS shared.HttpStatus FINAL:

  DEFINE PUBLIC STATIC PROPERTY Success             AS INTEGER NO-UNDO INITIAL 200 GET.
  DEFINE PUBLIC STATIC PROPERTY Created             AS INTEGER NO-UNDO INITIAL 201 GET.
  DEFINE PUBLIC STATIC PROPERTY BadRequest          AS INTEGER NO-UNDO INITIAL 400 GET.
  DEFINE PUBLIC STATIC PROPERTY NotFound            AS INTEGER NO-UNDO INITIAL 404 GET.
  DEFINE PUBLIC STATIC PROPERTY MethodNotAllowed    AS INTEGER NO-UNDO INITIAL 405 GET.
  DEFINE PUBLIC STATIC PROPERTY Conflict            AS INTEGER NO-UNDO INITIAL 409 GET.
  DEFINE PUBLIC STATIC PROPERTY UnprocessableEntity AS INTEGER NO-UNDO INITIAL 422 GET.
  DEFINE PUBLIC STATIC PROPERTY InternalServerError AS INTEGER NO-UNDO INITIAL 500 GET.
  DEFINE PUBLIC STATIC PROPERTY NotImplemented      AS INTEGER NO-UNDO INITIAL 501 GET.

END CLASS.
