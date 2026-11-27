from django.urls import path
from . import views

urlpatterns = [
    path(
        '',
        views.ListaCriaRelatosView.as_view(),
        name='lista-cria-relatos'
    ),
    path(
        'mapa/',
        views.ListaRelatosMapaView.as_view(),
        name='lista-relatos-mapa'
    ),
    path(
        '<int:pk>/',
        views.ExcluirRelatoView.as_view(),
        name='excluir-relato'
    ),
]