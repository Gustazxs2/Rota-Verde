from django.urls import path
from .views import CalcularRotaView, BuscarDestinoView, SugestoesDestinoView

urlpatterns = [
    path(
        "calcular/",
        CalcularRotaView.as_view(),
        name="calcular-rota"
    ),
    path(
        "buscar-destino/",
        BuscarDestinoView.as_view(),
        name="buscar-destino"
    ),

    path(
    "sugestoes-destino/",
    SugestoesDestinoView.as_view(),
    name="sugestoes-destino"
),
]