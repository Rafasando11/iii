import pandas as pd
import folium
from folium.plugins import HeatMap, MarkerCluster

# Cargar el dataset
df = pd.read_csv("fires_map.csv")

# Coordenadas centrales para inicializar los mapas (ajustar según los datos)
lat_center = df['latitude'].mean()
lon_center = df['longitude'].mean()
location_base = [lat_center, lon_center]
mapa1 = folium.Map(location=location_base, zoom_start=5)

# Extraer lista de coordenadas [lat, lon]
heat_data = df[['latitude', 'longitude']].values.tolist()

# Añadir HeatMap
HeatMap(heat_data).add_to(mapa1)
mapa1.save("mapa_calor.html")
mapa1
def get_color(brightness):
    if brightness > 350: return 'red'
    elif brightness > 320: return 'orange'
    else: return 'yellow'

mapa2 = folium.Map(location=location_base, zoom_start=5)

for _, row in df.iterrows():
    folium.Marker(
        location=[row['latitude'], row['longitude']],
        popup=f"Brillo: {row['brightness']}",
        icon=folium.Icon(color=get_color(row['brightness']), icon='fire')
    ).add_to(mapa2)

mapa2.save("mapa_marcadores.html")
mapa3 = folium.Map(location=location_base, zoom_start=5)
marker_cluster = MarkerCluster().add_to(mapa3)

for _, row in df.iterrows():
    folium.Marker(
        location=[row['latitude'], row['longitude']],
        icon=folium.Icon(color=get_color(row['brightness']), icon='fire')
    ).add_to(marker_cluster)

mapa3.save("mapa_cluster.html")
mapa4 = folium.Map(location=location_base, zoom_start=5)

# Crear grupos
aqua = folium.FeatureGroup(name='Satélite Aqua').add_to(mapa4)
terra = folium.FeatureGroup(name='Satélite Terra').add_to(mapa4)

for _, row in df.iterrows():
    target_group = aqua if row['satellite'] == 'A' else terra
    color_sat = 'blue' if row['satellite'] == 'A' else 'green'
    
    folium.Marker(
        location=[row['latitude'], row['longitude']],
        icon=folium.Icon(color=color_sat, icon='info-sign')
    ).add_to(target_group)

folium.LayerControl().add_to(mapa4)
mapa5 = folium.Map(location=location_base, zoom_start=5)

# Grupos por color
capa_roja = folium.FeatureGroup(name='Incendios Críticos (Rojo)').add_to(mapa5)
capa_naranja = folium.FeatureGroup(name='Incendios Medios (Naranja)').add_to(mapa5)
capa_amarilla = folium.FeatureGroup(name='Incendios Bajos (Amarillo)').add_to(mapa5)

for _, row in df.iterrows():
    color = get_color(row['brightness'])
    if color == 'red': destino = capa_roja
    elif color == 'orange': destino = capa_naranja
    else: destino = capa_amarilla
    
    folium.Marker(
        location=[row['latitude'], row['longitude']],
        icon=folium.Icon(color=color, icon='fire')
    ).add_to(destino)

folium.LayerControl().add_to(mapa5)
