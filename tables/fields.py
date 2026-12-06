def f(name, label, type="text", required=False, **extra):
    return dict(name=name, label=label, type=type, required=required, **extra)
