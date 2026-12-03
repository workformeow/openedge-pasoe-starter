BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS core.error.NotFoundError INHERITS core.error.ApiError:

  CONSTRUCTOR PUBLIC NotFoundError(INPUT pcResource AS CHARACTER):
    SUPER(SUBSTITUTE("&1 not found", pcResource), shared.HttpStatus:NotFound).
  END CONSTRUCTOR.

END CLASS.
