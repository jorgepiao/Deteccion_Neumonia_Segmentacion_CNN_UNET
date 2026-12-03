# Detección de Neumonía y COVID con Redes Neuronales Convolucionales

Aplicación de escritorio para apoyar la detección de **neumonía** en radiografías de tórax y de **COVID-19** en tomografías (CT scans), mediante segmentación pulmonar con **U-Net** y clasificación con **redes neuronales convolucionales (CNN)**. Incluye interfaz gráfica en **PyQt5** y almacenamiento de pacientes y resultados en **MySQL**.

> **Aviso:** este proyecto es un ejercicio académico/de portafolio. **No es un dispositivo médico ni sustituye el diagnóstico de un profesional.** No debe usarse con datos reales de pacientes.

---

## Características

- **Detección rápida**: selecciona una imagen y obtén la predicción (Neumonía o COVID) con su porcentaje.
- **Segmentación pulmonar** con U-Net como paso previo al clasificador de neumonía.
- **Gestión de pacientes**: alta, búsqueda, edición, eliminación y visualización de su radiografía/scan.
- **Gestión de usuarios** (doctores) con inicio de sesión.
- **Exportación** de la lista de pacientes y predicciones a Excel (`.xlsx`).
- **Temas de interfaz** (varios estilos CSS para Qt).

---

## Stack tecnológico

| Área | Tecnología |
|---|---|
| Redes neuronales | TensorFlow / Keras |
| Procesamiento de imagen | OpenCV, scikit-image, NumPy, Pillow |
| Interfaz gráfica | PyQt5 (Qt Designer `.ui`) |
| Base de datos | MySQL / MariaDB (`mysql-connector-python`) |
| Reportes | XlsxWriter |
| Entrenamiento | Google Colab (notebooks en `CNNs/`) |

---

## Arquitectura

```
Imagen de entrada
      │
      ▼
[ U-Net ]  ──►  máscara de pulmones (segmentación)
      │
      ▼
[ MatteMatting ]  ──►  recorte/limpieza con la máscara
      │
      ▼
[ CNN clasificadora ]  ──►  predicción (SI/NO + probabilidad)
      │
      ▼
[ MySQL ]  ──►  paciente + imagen + predicción
      │
      ▼
[ Interfaz PyQt5 ]
```

Para COVID se usa una CNN propia sobre las tomografías (sin la etapa U-Net).

---

## Estructura del proyecto

```
Deteccion_Neumonia/
├── CNNs/                              # Notebooks de entrenamiento (Colab)
│   ├── segmentacion_UNET.ipynb        # Entrena la U-Net de segmentación
│   ├── neumonia_segm_CNN.ipynb        # Segmentación + CNN de neumonía
│   └── covid_CNN.ipynb                # CNN de COVID
├── Deteccion_Neumonia_Covid/          # Aplicación de escritorio
│   ├── index.py                       # Lógica principal de la app
│   ├── metrics.py                     # Métricas (IoU, Dice)
│   ├── login.ui, ventanas/*.ui        # Interfaces Qt
│   ├── temas/*.css                    # Temas visuales
│   ├── modelo_rnc/                    # Modelos entrenados (.h5)
│   ├── data_val/                      # Imágenes de validación de ejemplo
│   └── img_salida/                    # Salidas generadas en tiempo de ejecución
├── datasets/links.txt                 # Enlaces a los datasets
├── schema.sql                         # Esquema de la base de datos
├── requirements.txt
└── README.md
```

---

## Requisitos

- **Python 3.9** (el modelo `.h5` fue guardado con Keras 2.7; ver nota de compatibilidad).
- **MySQL** o **MariaDB** en ejecución.
- Sistema con entorno gráfico (la app es de escritorio).

> Compatibilidad: `requirements.txt` fija TensorFlow 2.10.1 sobre Python 3.9. Con Python 3.12 (Keras 3) el modelo `.h5` legado puede no cargar correctamente.

---

## Instalación

```powershell
# 1. Crear y activar un entorno virtual con Python 3.9
py -3.9 -m venv .venv
.\.venv\Scripts\Activate.ps1

# 2. Instalar dependencias
pip install -r requirements.txt
```

---

## Base de datos

1. Crea la base de datos y las tablas:

   ```powershell
   mysql -u root -p < schema.sql
   ```

   Esto crea la BD `deteccion_neumonia_covid`, las tablas `paciente`, `radiografia_neumonia_paciente`, `scan_covid_paciente`, `doctor` y un usuario semilla `admin` / `admin`.

2. Configura las credenciales en `Deteccion_Neumonia_Covid/index.py` (líneas 26-31):

   ```python
   bd = mysql.connector.connect(
       host='localhost',
       user='tu_usuario',
       password='tu_password',
       database='deteccion_neumonia_covid'
   )
   ```

   > Por seguridad, **cambia la contraseña del usuario semilla** y no subas credenciales reales al repositorio.

---

## Modelos entrenados

La app espera tres modelos en `Deteccion_Neumonia_Covid/modelo_rnc/`:

| Archivo | Descripción | ¿Incluido? |
|---|---|---|
| `rnc_model_segm.h5` | Clasificador de neumonía | **Sí** |
| `model_segm.h5` | U-Net de segmentación pulmonar | No |
| `rnc_model_covid.h5` | Clasificador de COVID | No |

> **Importante:** solo se incluye `rnc_model_segm.h5`. Para usar las predicciones de neumonía completas y las de COVID debes generar los otros dos modelos (ver abajo). Sin ellos, la aplicación no arranca por completo.

### Cómo generar los modelos desde los notebooks

Los entrenamientos están en la carpeta `CNNs/` y fueron pensados para **Google Colab**. Los datasets se enlazan en `datasets/links.txt` (Google Drive). Deberás **ajustar las rutas** `drive/MyDrive/...` de cada notebook a tu propio Drive.

1. **`model_segm.h5` — U-Net de segmentación**
   - Notebook: `CNNs/segmentacion_UNET.ipynb`.
   - Dataset: Montgomery Set (carpetas `CXR_png`, `ManualMask/leftMask`, `ManualMask/rightMask`).
   - Ejecuta las celdas de arquitectura, métricas, carga de datos y entrenamiento.
   - Salida: `model_segm.h5`. Cópialo a `Deteccion_Neumonia_Covid/modelo_rnc/model_segm.h5`.

2. **`rnc_model_segm.h5` — Clasificador de neumonía** (ya incluido)
   - Notebook: `CNNs/neumonia_segm_CNN.ipynb`.
   - Requiere el `model_segm.h5` anterior (se usa para segmentar antes de clasificar).
   - Dataset: Chest X-Ray (carpetas `train/NORMAL`, `train/PNEUMONIA`, etc.).
   - Salida: `rnc_model_segm.h5`.

3. **`rnc_model_covid.h5` — Clasificador de COVID**
   - Notebook: `CNNs/covid_CNN.ipynb`.
   - Dataset: COVID-CT (carpetas `CT_COVID`, `CT_NonCOVID`).
   - Ejecuta la construcción del modelo y el entrenamiento.
   - Salida: `rnc_model_covid.h5`.

> Cada notebook fija semillas (`seed=42`) para reproducibilidad, pero las rutas y los datasets deben prepararse manualmente.

---

## Uso

La app usa **rutas relativas**, por lo que debe ejecutarse desde su carpeta:

```powershell
cd Deteccion_Neumonia_Covid
python index.py
```

---

## Resultados

Métricas reportadas por los notebooks incluidos (sobre sus respectivos conjuntos de prueba):

| Modelo | Métrica | Valor |
|---|---|---|
| COVID (CNN) | Accuracy | ~69 % – 71 % |
| Neumonía (CNN) | Accuracy (test) | ~79.6 % |
| Neumonía (CNN) | Accuracy (train) | 100 % (indicio de sobreajuste) |
| U-Net | Épocas entrenadas | 10 |

> Las cifras son las obtenidas en los notebooks y **no** deben interpretarse como precisión clínica. El clasificador de neumonía muestra sobreajuste (train 100 % vs. test ~80 %).

---

## Limitaciones

- No es un producto médico; requiere validación clínica antes de cualquier uso real.
- El clasificador de neumonía presenta sobreajuste.
- El entrenamiento no está automatizado fuera de los notebooks de Colab.
- Los datasets externos no se incluyen; deben descargarse desde `datasets/links.txt`.
- Solo se distribuye uno de los tres modelos necesarios para la app completa.
- Dependencia de versiones antiguas (Python 3.9 / TensorFlow 2.10) por el formato del modelo.

---

## Seguridad

- Las contraseñas de los usuarios se almacenan **en texto plano** y la comparación es directa. Es una deuda técnica conocida; en producción debería usarse hashing (p. ej. bcrypt).
- No incluyas credenciales ni datos de pacientes reales en el repositorio.

---

## Datasets y créditos

- **Chest X-Ray Images (Neumonía):** K. Daniel et al. (Kaggle).
- **COVID-CT:** Zhao et al., *COVID-CT-Dataset*.
- **Montgomery Set (segmentación pulmonar):** Jaeger et al., NIH.

Consulta los enlaces en `datasets/links.txt`. Respeta las licencias de cada dataset.

---

## Autor

**Jorge**

## Licencia

Distribuido bajo la licencia **MIT**. Ver `LICENSE`.
