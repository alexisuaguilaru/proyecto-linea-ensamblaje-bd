from mimesis import Field, Locale

def get_default_field(
        seed: int = 8013
    ) -> Field:

    return Field(Locale.ES_MX, seed=seed)