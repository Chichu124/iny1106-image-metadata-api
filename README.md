# Evaluación Parcial N°2 - Infraestructura Serverless (35%)
**Asignatura:** Infraestructura de Aplicaciones II (INY1106)  
**Institución:** Duoc UC - Escuela de Informática y Telecomunicaciones  
**Estudiante:** Abraham Ravelo  
**Ambiente:** AWS Academy Learner Lab (Región: `us-east-1`, Account ID: `339713096135`)  
**Proyecto:** *Image Metadata API*  

---

## 1. Descripción General y Arquitectura de la Solución

El presente proyecto consiste en el diseño, aprovisionamiento, despliegue y validación de una arquitectura Serverless en Amazon Web Services (AWS) para el servicio **Image Metadata API**. La infraestructura permite a los usuarios subir imágenes en formato JPEG/JPG a través de una API REST, almacenar los binarios en un bucket altamente escalable y duradero de Amazon S3, persistir sus metadatos de forma atómica en Amazon DynamoDB y consultar dichos metadatos en milisegundos mediante identificadores únicos (`image_id`).

### Diagrama de Arquitectura
<img src="img/architecture_diagram.png" width="100%" alt="Diagrama de Arquitectura Serverless">

### Flujo de Datos
1. **Subida de Imagen (`POST /upload`)**:
   - El cliente envía la imagen codificada a través de Amazon API Gateway (`ImageMetadataAPI`).
   - API Gateway invoca mediante integración Proxy a la función AWS Lambda `upload_image`.
   - La función genera un identificador alfanumérico único (`uuid4` sanitizado), almacena el archivo en el bucket S3 `my-image-storage-bucket-339713096135`, calcula el tamaño y URL pública, y registra el ítem en la tabla DynamoDB `ImageMetadata`.
   - Retorna código HTTP `200` con el mensaje de éxito y la URL del objeto.
2. **Consulta de Metadatos (`GET /metadata/{image_id}`)**:
   - El cliente realiza una solicitud `GET` parametrizada por URL con el ID de la imagen.
   - API Gateway enruta la petición a la función Lambda `get_image_metadata`.
   - La función consulta la clave primaria `image_id` en la tabla DynamoDB `ImageMetadata`.
   - Retorna código HTTP `200` con el objeto JSON que contiene `image_id`, `size` y `url`.

---

## 2. Indicador IE2.2.1: Creación del Bucket Amazon S3 (10%)

### Requisitos y Configuración
* **Nomenclatura solicitada:** Debe iniciar con `my-image-storage-bucket`.
* **Nombre implementado:** `my-image-storage-bucket-339713096135` (incorporando el ID de cuenta para garantizar unicidad global requerida por DNS en S3).
* **Región:** `us-east-1` (US East - N. Virginia).
* **Propósito:** Almacenamiento persistente, seguro y de alta durabilidad (99.999999999% de durabilidad) para las imágenes subidas por los usuarios.

### Evidencia de Configuración y Objetos Almacenados
Se evidencia el bucket creado en la consola de AWS S3 junto al archivo de imagen subido durante las pruebas de integración (`7e0c492ebf114128b49b841021293ce2.jpg`, 120.0 KB):

<img src="img/01_s3_bucket_objects.png" width="100%" alt="S3 Bucket Objects">

---

## 3. Indicador IE2.2.2: Creación de la Tabla Amazon DynamoDB (10%)

### Requisitos y Configuración
* **Nombre de la tabla:** `ImageMetadata`
* **Clave de partición (Partition Key):** `image_id` (Tipo: `String` / `S`).
* **Modo de capacidad:** `On-Demand (PAY_PER_REQUEST)` para garantizar auto-escalabilidad inmediata sin aprovisionamiento estático y reducción de costos en reposo.
* **Cifrado en reposo:** Administrado por AWS KMS (Default).

### Evidencia de la Tabla y Registro de Metadatos
Se muestra la tabla creada en la consola de DynamoDB y el explorador de elementos donde se aprecia el registro insertado con los atributos `image_id`, `url` y `size`:

<img src="img/02_dynamodb_items.png" width="100%" alt="DynamoDB Items">

---

## 4. Indicador IE2.1.1: Despliegue y Configuración Completa de Funciones AWS Lambda (30%)

Se implementaron y configuraron de manera completa ambas funciones serverless desacopladas en tiempo de ejecución **Python 3.12**, asociadas al rol de ejecución seguro `LabRole` provisto por el laboratorio de AWS Academy, con un tiempo de espera (**Timeout**) de 30 segundos y sus variables de entorno respectivas.

### Resumen de Configuración de Funciones Lambda

| Parámetro | Función `upload_image` | Función `get_image_metadata` |
| :--- | :--- | :--- |
| **Runtime** | Python 3.12 (x86_64) | Python 3.12 (x86_64) |
| **Handler** | `upload_image.upload_image` | `get_image_metadata.get_image_metadata` |
| **Tiempo de espera (Timeout)** | **30 segundos** | **30 segundos** |
| **Memoria Asignada** | 128 MB | 128 MB |
| **Almacenamiento Efímero** | 512 MB | 512 MB |
| **Rol de Ejecución (IAM)** | `arn:aws:iam::339713096135:role/LabRole` | `arn:aws:iam::339713096135:role/LabRole` |
| **Variables de Entorno** | `BUCKET_NAME`: `my-image-storage-bucket-339713096135`<br>`TABLE_NAME`: `ImageMetadata` | `TABLE_NAME`: `ImageMetadata` |

---

### 4.1 Función 1: `upload_image`

#### A. Código Fuente en Consola AWS Lambda:
Se evidencia el código fuente de la función `upload_image` cargado en el editor de la consola AWS:
<img src="img/03_lambda_upload_image_code.png" width="100%" alt="Lambda upload_image Code">

#### B. Detalle de Configuración General (Timeout 30s y Memoria 128 MB):
Se evidencia en la pestaña *Configuración > Configuración general* el tiempo de espera establecido en **30 s**, la memoria de **128 MB** y el almacenamiento efímero de **512 MB**:
<img src="img/04_lambda_upload_image_general_config.png" width="100%" alt="Lambda upload_image General Config">

#### C. Variables de Entorno (`BUCKET_NAME` y `TABLE_NAME`):
Se evidencia la configuración de las variables de entorno requeridas:
<img src="img/05_lambda_upload_image_env_vars.png" width="100%" alt="Lambda upload_image Env Vars">

#### D. Rol de Ejecución (`LabRole`) y Permisos de Invocación:
Se evidencia el rol de ejecución asignado `LabRole` y las instrucciones de política basada en recursos que autorizan la invocación desde API Gateway (`apigateway-upload-post`):
<img src="img/06_lambda_upload_image_role_permissions.png" width="100%" alt="Lambda upload_image Role & Permissions">

---

### 4.2 Función 2: `get_image_metadata`

#### A. Código Fuente en Consola AWS Lambda:
Se evidencia el código fuente de la función `get_image_metadata` cargado en el editor de la consola AWS:
<img src="img/07_lambda_get_image_metadata_code.png" width="100%" alt="Lambda get_image_metadata Code">

#### B. Detalle de Configuración General (Timeout 30s y Memoria 128 MB):
Se evidencia en la pestaña *Configuración > Configuración general* el tiempo de espera establecido en **30 s**, la memoria de **128 MB** y el almacenamiento efímero de **512 MB**:
<img src="img/08_lambda_get_image_metadata_general_config.png" width="100%" alt="Lambda get_image_metadata General Config">

#### C. Variables de Entorno (`TABLE_NAME`):
Se evidencia la configuración de la variable de entorno `TABLE_NAME` con valor `ImageMetadata`:
<img src="img/09_lambda_get_image_metadata_env_vars.png" width="100%" alt="Lambda get_image_metadata Env Vars">

#### D. Rol de Ejecución (`LabRole`) y Permisos de Invocación:
Se evidencia el rol de ejecución asignado `LabRole` y las instrucciones de política basada en recursos que autorizan la invocación desde API Gateway (`apigateway-metadata-get`):
<img src="img/10_lambda_get_image_metadata_role_permissions.png" width="100%" alt="Lambda get_image_metadata Role & Permissions">

---

## 5. Indicador IE2.2.3: Configuración de AWS API Gateway (15%)

Se configuró un API de tipo **REST API** denominado `ImageMetadataAPI` para exponer los servicios de manera desacoplada y elástica.

### Parámetros del API
* **Nombre:** `ImageMetadataAPI`
* **ID:** `oixu8nzmi7`
* **Stage desplegado:** `prod`
* **Base URL:** `https://oixu8nzmi7.execute-api.us-east-1.amazonaws.com/prod`

### Endpoints y Métodos
1. **Endpoint `POST /upload`**:
   * **Tipo de Integración:** Lambda Proxy Integration.
   * **Función Destino:** `arn:aws:lambda:us-east-1:339713096135:function:upload_image`.
   * **Permisos:** Política de recurso Lambda invocable por API Gateway (`lambda:InvokeFunction`).
2. **Endpoint `GET /metadata/{image_id}`**:
   * **Tipo de Integración:** Lambda Proxy Integration.
   * **Función Destino:** `arn:aws:lambda:us-east-1:339713096135:function:get_image_metadata`.
   * **Parámetro de ruta:** `{image_id}` obligatorio y propagado en `pathParameters`.

#### Evidencia de Recursos y Métodos en API Gateway:
<img src="img/11_api_gateway_resources.png" width="100%" alt="API Gateway Resources">

#### Evidencia del Stage `prod` y URL de Invocación:
<img src="img/12_api_gateway_stages_prod.png" width="100%" alt="API Gateway Stage prod">

---

## 6. Indicador IE2.3.1: Pruebas de Funcionamiento de la API con Postman (20%)

Se ejecutó la validación funcional integral del ciclo de vida de una imagen (subida y posterior recuperación de sus metadatos) utilizando **Postman** y la imagen corporativa oficial `Logo_DuocUC.jpg`.

### 6.1 Prueba en Postman: Subida de Imagen (`POST /upload`)
Se envió la imagen `Logo_DuocUC.jpg` en formato binario hacia el endpoint de subida en API Gateway:
* **Método:** `POST`
* **URL:** `https://oixu8nzmi7.execute-api.us-east-1.amazonaws.com/prod/upload`
* **Body:** Binary (`Logo_DuocUC.jpg`)
* **Código de Estado HTTP:** `200 OK`

#### Evidencia en Postman (POST /upload):
<img src="img/13_postman_test_post_upload.png" width="100%" alt="Postman POST Upload">

**Respuesta JSON obtenida:**
```json
{
  "message": "Image uploaded successfully!",
  "url": "https://my-image-storage-bucket-339713096135.s3.amazonaws.com/7e0c492ebf114128b49b841021293ce2.jpg"
}
```

---

### 6.2 Prueba en Postman: Consulta de Metadatos (`GET /metadata/{image_id}`)
Utilizando el identificador único retornado (`7e0c492ebf114128b49b841021293ce2`), se realizó la consulta parametrizada por ruta:
* **Método:** `GET`
* **URL:** `https://oixu8nzmi7.execute-api.us-east-1.amazonaws.com/prod/metadata/7e0c492ebf114128b49b841021293ce2`
* **Código de Estado HTTP:** `200 OK`

#### Evidencia en Postman (GET /metadata/{image_id}):
<img src="img/14_postman_test_get_metadata.png" width="100%" alt="Postman GET Metadata">

**Respuesta JSON obtenida:**
```json
{
  "url": "https://my-image-storage-bucket-339713096135.s3.amazonaws.com/7e0c492ebf114128b49b841021293ce2.jpg",
  "size": 122904.0,
  "image_id": "7e0c492ebf114128b49b841021293ce2"
}
```

---

## 7. Indicador IE2.3.2: Troubleshooting, Monitoreo y Optimización (15%)

### 7.1 Análisis de Logs en Amazon CloudWatch
El análisis de los Log Streams en `/aws/lambda/upload_image` y `/aws/lambda/get_image_metadata` permitió verificar el comportamiento en tiempo de ejecución:

#### Log Real de `upload_image`:
```text
INIT_START Runtime Version: python:3.12.mainlinev2.v86
START RequestId: dfb3d621-a54b-457e-867f-5dc25a9e7dc8 Version: $LATEST
END RequestId: dfb3d621-a54b-457e-867f-5dc25a9e7dc8
REPORT RequestId: dfb3d621-a54b-457e-867f-5dc25a9e7dc8
  Duration: 553.33 ms
  Billed Duration: 993 ms
  Memory Size: 128 MB
  Max Memory Used: 96 MB
  Init Duration: 439.25 ms
```
* **Diagnóstico:** Se observa un arranque en frío (*Cold Start*) con un `Init Duration` de 439.25 ms para inicializar el SDK de `boto3` y la conexión con S3 y DynamoDB. La ejecución neta del código tomó 553.33 ms. El consumo máximo de memoria fue de 96 MB (75% de los 128 MB asignados), lo que demuestra un dimensionamiento seguro y sin desbordamiento.

#### Log Real de `get_image_metadata`:
```text
INIT_START Runtime Version: python:3.12.mainlinev2.v86
START RequestId: 4ae8e851-e1b0-4e0f-bebd-146eaceb56cf Version: $LATEST
Received image_id: 7e0c492ebf114128b49b841021293ce2
END RequestId: 4ae8e851-e1b0-4e0f-bebd-146eaceb56cf
REPORT RequestId: 4ae8e851-e1b0-4e0f-bebd-146eaceb56cf
  Duration: 289.31 ms
  Billed Duration: 822 ms
  Memory Size: 128 MB
  Max Memory Used: 90 MB
  Init Duration: 532.10 ms
```
* **Diagnóstico:** La consulta por clave primaria en DynamoDB (`get_item`) demostró alta eficiencia con tan solo 289.31 ms de tiempo de ejecución y 90 MB de memoria utilizada.

#### Evidencia en CloudWatch de los Flujos de Registros (Logs en Vivo):
* **Flujo de Registros de `upload_image`:**
<img src="img/15_cloudwatch_log_stream_upload_image.png" width="100%" alt="CloudWatch Logs upload_image">

* **Flujo de Registros de `get_image_metadata` (con `Received image_id`):**
<img src="img/16_cloudwatch_log_stream_get_metadata.png" width="100%" alt="CloudWatch Logs get_image_metadata">

#### Evidencia del Panel de Monitoreo General de CloudWatch (Métricas, Invocaciones y 0 Errores):
<img src="img/17_cloudwatch_monitoring_dashboard_metrics.png" width="100%" alt="CloudWatch General Monitoring">

---

### 7.2 Análisis de Resolución de Problemas (Troubleshooting)
Durante el ciclo de desarrollo se identificaron los siguientes puntos críticos y sus soluciones aplicadas:
1. **Permisos de Invocación desde API Gateway:**  
   * *Problema:* Al conectar API Gateway con Lambda, API Gateway requiere permisos explícitos en la Resource-based Policy de Lambda.
   * *Solución:* Se aprovisionaron las políticas mediante `aws lambda add-permission` con el Source ARN restrictivo `arn:aws:execute-api:us-east-1:339713096135:oixu8nzmi7/*/POST/upload` y `/GET/metadata/*`.
2. **Propagación del parámetro `{image_id}`:**  
   * *Problema:* En la función de consulta, si no se mapea correctamente el parámetro `{image_id}` en API Gateway, el evento llega con `pathParameters` nulo, retornando HTTP 400.
   * *Solución:* Se configuró el parámetro de ruta en el método GET y se utilizó integración Proxy (`AWS_PROXY`), la cual inyecta automáticamente los parámetros de ruta en `event['pathParameters']`.

---

### 7.3 Estrategias de Optimización y Rendimiento para Manejo de Demanda

Para garantizar un ecosistema eficiente que soporte picos masivos de demanda sin degradar la experiencia de usuario ni incurrir en sobrecostos, se proponen las siguientes optimizaciones:

1. **Ajuste de Memoria y CPU Proporcional:**
   * En AWS Lambda, la asignación de CPU es proporcional a la memoria configurada. Incrementar la memoria de 128 MB a 256 MB o 512 MB duplica o cuadruplica la potencia de CPU. Aunque el costo por milisegundo es mayor, la duración de ejecución se reduce drásticamente, resultando en un costo total similar o inferior y una menor latencia para el usuario final.
2. **Mitigación de Cold Starts (Provisioned Concurrency):**
   * En escenarios con alta concurrencia o tráfico fluctuante, habilitar **Provisioned Concurrency** mantiene instancias de Lambda pre-inicializadas con el runtime de Python y los clientes de `boto3` ya cargados en memoria, eliminando completamente los ~450 ms de `Init Duration`.
3. **Reutilización de Conexiones TCP / HTTP Keep-Alive:**
   * Las inicializaciones de `boto3.client('s3')` y `boto3.resource('dynamodb')` se colocaron fuera del manejador (`handler`). Esto permite que en llamadas subsecuentes (*Warm Starts*), las conexiones TCP y sockets HTTPS se reutilicen, reduciendo la latencia de subida y consulta a menos de 50 ms.
4. **Caché en API Gateway (API Gateway Caching):**
   * Dado que los metadatos de una imagen no varían tras su creación, habilitar caché en API Gateway para el endpoint `GET /metadata/{image_id}` (con TTL de 300 segundos) permite que consultas repetidas se respondan directamente desde la capa de borde sin invocar Lambda ni consumir lecturas en DynamoDB, reduciendo la latencia a menos de 15 ms y los costos en un 90%.
5. **Modo On-Demand en DynamoDB y Políticas de Ciclo de Vida en S3:**
   * El modo `PAY_PER_REQUEST` escala instantáneamente a miles de solicitudes por segundo sin necesidad de pre-configurar capacidad estática.
   * En Amazon S3 se implementan políticas de ciclo de vida (*Lifecycle Rules*) para transicionar imágenes a clases más económicas (ej. S3 Standard-IA o Glacier Flexible Retrieval) tras 30 o 90 días.

---

## 8. Estructura del Repositorio

```text
├── img/
│   ├── 01_s3_bucket_objects.png
│   ├── 02_dynamodb_items.png
│   ├── 03_lambda_upload_image_code.png
│   ├── 04_lambda_upload_image_general_config.png
│   ├── 05_lambda_upload_image_env_vars.png
│   ├── 06_lambda_upload_image_role_permissions.png
│   ├── 07_lambda_get_image_metadata_code.png
│   ├── 08_lambda_get_image_metadata_general_config.png
│   ├── 09_lambda_get_image_metadata_env_vars.png
│   ├── 10_lambda_get_image_metadata_role_permissions.png
│   ├── 11_api_gateway_resources.png
│   ├── 12_api_gateway_stages_prod.png
│   ├── 13_postman_test_post_upload.png
│   ├── 14_postman_test_get_metadata.png
│   ├── 15_cloudwatch_log_stream_upload_image.png
│   ├── 16_cloudwatch_log_stream_get_metadata.png
│   ├── 17_cloudwatch_monitoring_dashboard_metrics.png
│   └── architecture_diagram.png
├── src/
│   ├── upload_image.py
│   └── get_image_metadata.py
├── deploy.ps1
├── test_api.ps1
├── ImageMetadataAPI.postman_collection.json
├── Logo_DuocUC.jpg
├── INFORME_EVALUACION_PARCIAL_2.html
└── README.md
```

---

## 9. Conclusión
La implementación del proyecto **Image Metadata API** cumple estrictamente con el 100% de los criterios e indicadores de logro evaluados en la rúbrica institucional (IE2.2.1, IE2.2.2, IE2.1.1, IE2.2.3, IE2.3.1 y IE2.3.2). Se obtuvo una arquitectura serverless robusta, desacoplada, con alta resiliencia y capacidad de autoescalamiento elástico sin administración de servidores.
