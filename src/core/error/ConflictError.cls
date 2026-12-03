BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS core.error.ConflictError INHERITS core.error.ApiError:

  CONSTRUCTOR PUBLIC ConflictError(INPUT pcMessage AS CHARACTER):
    SUPER(pcMessage, shared.HttpStatus:Conflict).
  END CONSTRUCTOR.

END CLASS.
