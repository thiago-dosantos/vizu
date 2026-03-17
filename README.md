# Vizu

![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-green)
![Status](https://img.shields.io/badge/Status-Experimental-orange)

Vizu é um aplicativo mobile desenvolvido em Flutter que permite registrar e visualizar ocorrências geolocalizadas diretamente em um mapa.

O aplicativo funciona como um mapa colaborativo onde usuários podem registrar eventos como assaltos, furtos, tentativas ou outras ocorrências, permitindo visualizar áreas com maior incidência através de marcadores e heatmap.

# Funcionalidades

## Mapa Interativo

- O aplicativo inicia exibindo um mapa com a localização atual do usuário.
- Utiliza Google Maps para renderização e interação com o mapa.

## Registro de Ocorrências

O usuário pode registrar uma ocorrência contendo:

- Tipo de ocorrência
- Título
- Descrição
- Localização no mapa
- Data e hora do ocorrido

## Marcadores no Mapa

Cada ocorrência registrada aparece no mapa com ícones específicos de acordo com o tipo, permitindo rápida identificação visual.

## Filtro de Ocorrências

É possível ativar ou desativar tipos de ocorrência, filtrando o que será exibido no mapa.

## Heatmap

Visualização em mapa de calor para identificar regiões com maior concentração de ocorrências.

# Tecnologias Utilizadas

O aplicativo foi desenvolvido utilizando Flutter e as seguintes dependências:

- flutter_localizations
- uuid
- cupertino_icons
- font_awesome_flutter
- flutter_native_splash
- path
- intl
- sqflite
- geolocator
- google_maps_flutter
- geocoding

## Principais recursos

Google Maps Flutter  
Renderização do mapa e criação de marcadores.

Geolocator  
Obtenção da localização atual do usuário.

Geocoding  
Conversão entre coordenadas geográficas e endereços.

SQFlite  
Armazenamento local das ocorrências registradas.

Intl  
Formatação de datas e horários.

# Interface e Design

O design do aplicativo foi desenvolvido com foco em simplicidade, rapidez no registro de ocorrências e visualização clara no mapa.

I.A utiliza para criação da logo do aplicativo e inspiração no estilo visual da interface.

# Download

[Link do APK](https://drive.google.com/file/d/1HPdV02OMweLoURvkIvhiGO1FD1HWvk5n/view?usp=sharing)

~Não disponível para IOS até o momento~