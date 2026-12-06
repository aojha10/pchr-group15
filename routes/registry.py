ROUTES = []

def route(rule, methods=("GET",)):
    def register(view):
        ROUTES.append((rule, view, list(methods)))
        return view
    return register
