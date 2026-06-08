# Bridge Mind

> Plataforma terapéutica digital para la conexión entre pacientes y psicólogos.

---

## Tabla de Contenidos

1. [Objetivo de la aplicación](#1-objetivo-de-la-aplicación)
2. [Arquitectura utilizada](#2-arquitectura-utilizada)
3. [Tecnologías y dependencias](#3-tecnologías-y-dependencias)
4. [Estructura de carpetas](#4-estructura-de-carpetas)
5. [Funcionalidades de cada módulo](#5-funcionalidades-de-cada-módulo)
6. [Pantallas y navegación](#6-pantallas-y-navegación)
7. [Modelos de datos](#7-modelos-de-datos)
8. [Servicios Firebase utilizados](#8-servicios-firebase-utilizados)
9. [Casos de uso identificables](#9-casos-de-uso-identificables)
10. [Diagramas UML derivados del código](#10-diagramas-uml-derivados-del-código)
11. [Requerimientos funcionales y no funcionales](#11-requerimientos-funcionales-y-no-funcionales)
12. [Flujo de autenticación](#12-flujo-de-autenticación)
13. [Configuración e instalación](#13-configuración-e-instalación)
14. [Posibles mejoras futuras](#14-posibles-mejoras-futuras)

---

## 1. Objetivo de la aplicación

**Bridge Mind** es una aplicación móvil desarrollada en Flutter que actúa como un puente de comunicación terapéutica entre pacientes y psicólogos. Su propósito principal es facilitar el seguimiento remoto de los pacientes mediante herramientas digitales que complementan la terapia presencial.

### Objetivos específicos:

-   **Registro emocional diario**: Permitir al paciente registrar su estado emocional cada día con intensidad, causa y comentarios.
-   **Asignación de actividades terapéuticas**: El psicólogo puede crear tareas personalizadas (ejercicios de respiración, relajación, lecturas, videos) y asignarlas a sus pacientes.
-   **Comunicación bidireccional**: Chat en tiempo real entre paciente y psicólogo.
-   **Gestión de citas**: Agenda de citas con modalidad presencial u online.
-   **Sistema de alertas**: El paciente puede solicitar ayuda urgente y el psicólogo recibe notificaciones.
-   **Diario terapéutico**: Espacio privado para que el paciente escriba reflexiones, con etiquetas categorizadas.
-   **Notas clínicas**: El psicólogo documenta observaciones, evolución, acuerdos y metas de cada sesión.
-   **Vinculación mediante código**: Sistema seguro de vinculación paciente-psicólogo mediante código de 6 dígitos.

La aplicación opera completamente bajo el **plan Spark (gratuito) de Firebase**, utilizando exclusivamente Firestore para almacenamiento (sin Firebase Storage).

---

## 2. Arquitectura utilizada

### Patrón arquitectónico: MVC-VM (Model-View-Controller Variant with ViewModel)

La aplicación sigue una variante de **Modelo-Vista-Controlador** donde:

-   **Modelo**: Clases Dart inmutables en `lib/models/` con métodos `fromMap()`/`toMap()` para serialización Firestore.
-   **Vista**: Widgets Flutter en `lib/screens/` que renderizan la UI y responden a eventos del usuario.
-   **Lógica de negocio**: Servicios en `lib/services/` y acceso directo a Firestore desde las pantallas mediante StreamBuilder y llamadas asíncronas.

### Gestión de estado: Provider

Se utiliza **Provider** (`^6.1.2`) con `ChangeNotifier`, aunque su uso es mínimo — solo existe un ViewModel (`QuotesViewModel`) y la pantalla que lo consume (`HomeScreen`) no está ruteada actualmente. La mayoría de las pantallas manejan su estado localmente con `StatefulWidget` y `StreamBuilder` de Firestore.

### Patrón de datos: Acceso directo a Firestore

No existe una capa de repositorio o abstracción. Cada pantalla realiza llamadas directas a `FirebaseFirestore.instance` para:

-   Lecturas en tiempo real mediante `.snapshots()` (StreamBuilder)
-   Escrituras mediante `.add()`, `.set()`, `.update()`
-   Lecturas puntuales mediante `.get()`

### Flujo de datos:

```
Firestore → StreamBuilder/Future → Widget State → UI (build)
                     ↓
          Usuario interactúa
                     ↓
          Llamada asíncrona a Firestore
                     ↓
          Actualización del Stream (real-time)
                     ↓
          Reconstrucción del Widget
```

### Manejo de errores:

-   Cada operación Firestore está envuelta en bloques `try/catch`
-   Los errores se muestran mediante `ScaffoldMessenger.showSnackBar()`
-   Las operaciones de lectura usan `StreamBuilder` que maneja estados: `waiting`, `error`, `hasData`

---

## 3. Tecnologías y dependencias

### Entorno de desarrollo

| Herramienta | Versión |
|---|---|
| Flutter | 3.44.1 (stable) |
| Dart | SDK >=3.0.0 <4.0.0 |
| Firebase CLI | 15.19.0 |
| Firebase Project | bridgemind-e8d53 |

### Dependencias principales

| Paquete | Versión | Propósito |
|---|---|---|
| `flutter` | SDK | Framework de UI multiplataforma |
| `firebase_core` | ^3.1.0 | Inicialización de Firebase |
| `firebase_auth` | ^5.1.0 | Autenticación por email/contraseña |
| `cloud_firestore` | ^5.1.0 | Base de datos NoSQL en tiempo real |
| `firebase_messaging` | ^15.0.0 | Notificaciones push (FCM) |
| `provider` | ^6.1.2 | Gestión de estado |
| `google_generative_ai` | ^0.4.0 | Integración con IA Gemini |
| `http` | ^1.2.1 | Cliente HTTP (API de quotes) |
| `shared_preferences` | ^2.2.3 | Almacenamiento local (caché offline) |
| `connectivity_plus` | ^6.0.3 | Detección de conectividad |
| `url_launcher` | ^6.3.0 | Apertura de URLs/enlaces externos |
| `cupertino_icons` | ^1.0.8 | Iconos iOS |
| `flutter_lints` | ^5.0.0 | Reglas de lint (dev) |

### Firebase Services habilitados

| Servicio | Estado | Uso en la app |
|---|---|---|
| Firebase Authentication | ✅ | Email/password |
| Cloud Firestore | ✅ | Toda la persistencia |
| Firebase Cloud Messaging | ✅ | Registro de tokens push |
| Firebase Storage | ❌ | No usado (plan Spark) |
| Firebase Functions | ❌ | No usado |
| Firebase Hosting | ❌ | No usado |

---

## 4. Estructura de carpetas

```
bridgemind/
├── android/                          # Configuración nativa Android
├── ios/                              # Configuración nativa iOS
├── lib/                              # Código fuente Dart
│   ├── main.dart                     # Punto de entrada, rutas, tema
│   ├── firebase_options.dart         # Configuración Firebase por plataforma
│   │
│   ├── data/                         # Datos estáticos (plantillas)
│   │   ├── activity_templates.dart   # 10 plantillas de actividades terapéuticas
│   │   └── diagnosis_templates.dart  # 15 plantillas de diagnósticos clínicos
│   │
│   ├── models/                       # Modelos de datos
│   │   ├── models.dart               # Archivo barrel (reexporta todos)
│   │   ├── app_user.dart             # Usuarios (patients + psychologists)
│   │   ├── emotion_record.dart       # Registros emocionales
│   │   ├── journal_entry.dart        # Entradas del diario
│   │   ├── task.dart                 # Tareas/actividades terapéuticas
│   │   ├── task_evidence.dart        # Evidencias de tareas
│   │   ├── appointment.dart          # Citas
│   │   ├── alert.dart                # Alertas (solicitudes de ayuda)
│   │   ├── chat.dart                 # Chats (conversación + mensajes)
│   │   ├── session_note.dart         # Notas de sesión clínica
│   │   ├── resource.dart             # Recursos/material asignado
│   │   ├── link_code.dart            # Códigos de vinculación
│   │   ├── fcm_notification.dart     # Notificaciones FCM
│   │   └── quote_model.dart          # Citas inspiracionales (API externa)
│   │
│   ├── screens/                      # Pantallas de la aplicación
│   │   ├── splash_screen.dart        # Splash animado + selección de rol
│   │   ├── home_screen.dart          # [Legacy] Pantalla de quotes
│   │   │
│   │   ├── auth/
│   │   │   └── login_screen.dart     # Login/registro email+password
│   │   │
│   │   ├── patient/                  # Pantallas del paciente
│   │   │   ├── home_patient_screen.dart
│   │   │   ├── chat_therapist_screen.dart
│   │   │   ├── profile_patient_screen.dart
│   │   │   ├── diary_screen.dart
│   │   │   ├── exercises_screen.dart
│   │   │   ├── emotion_record_screen.dart
│   │   │   ├── appointments_patient_screen.dart
│   │   │   └── resources_screen.dart
│   │   │
│   │   └── psychologist/             # Pantallas del psicólogo
│   │       ├── dashboard_psychologist_screen.dart
│   │       ├── patients_list_screen.dart
│   │       ├── patient_detail_screen.dart
│   │       ├── appointments_screen.dart
│   │       ├── chat_patient_screen.dart
│   │       ├── emotion_history_screen.dart
│   │       ├── create_task_screen.dart
│   │       ├── patient_tasks_screen.dart
│   │       ├── session_notes_screen.dart
│   │       ├── psychologist_profile_screen.dart
│   │       ├── alerts_screen.dart
│   │       ├── link_patient_screen.dart
│   │       └── link_student_screen.dart
│   │
│   ├── services/                     # Servicios y lógica de negocio
│   │   ├── notification_service.dart # FCM push notifications
│   │   ├── cache_service.dart        # Caché offline (SharedPreferences)
│   │   ├── api_service.dart          # Cliente HTTP (zenquotes.io)
│   │   ├── connectivity_service.dart # Detector de conectividad
│   │   └── database_setup.dart       # Setup inicial de Firestore
│   │
│   └── viewmodels/                   # ViewModels (Provider)
│       └── quotes_viewmodel.dart     # ViewModel de quotes inspiracionales
│
├── test/
│   └── widget_test.dart              # [Vacío] Test por defecto
│
├── scripts/
│   └── migrate-custom-claims.js      # Script de migración de roles
│
├── firebase.json                     # Configuración del proyecto Firebase
├── firestore.rules                   # Reglas de seguridad de Firestore
├── firestore.indexes.json            # Índices compuestos de Firestore
├── pubspec.yaml                      # Manifiesto de dependencias Dart
├── analysis_options.yaml             # Configuración de lint
└── README.md                         # Este documento
```

---

## 5. Funcionalidades de cada módulo

### Módulo de autenticación (`lib/screens/auth/`)

| Funcionalidad | Descripción |
|---|---|
| **Login email/password** | Autenticación mediante Firebase Auth con soporte offline |
| **Registro de nuevos usuarios** | Creación de cuenta con nombre, apellido, email y contraseña |
| **Selección de rol** | El usuario elige entre "paciente" o "psicólogo" en el splash |
| **Persistencia de sesión** | Verificación automática al iniciar la app (splash → home según rol) |
| **Caché offline** | Login sin internet usando credenciales almacenadas localmente |

### Módulo del paciente (`lib/screens/patient/`)

| Pantalla | Funcionalidades |
|---|---|
| **Dashboard** (`home_patient_screen`) | Saludo personalizado, registro emocional del día, próxima cita, grid de acciones rápidas (Chat, Diario, Actividades, Recursos), tip diario contextual, botón "Solicitar ayuda", botón de emergencia 911 |
| **Chat** (`chat_therapist_screen`) | Mensajería en tiempo real con el psicólogo vinculado, lista de mensajes scrollable |
| **Perfil** (`profile_patient_screen`) | Datos del perfil, información del psicólogo vinculado, generación y copia del código de vinculación |
| **Diario terapéutico** (`diary_screen`) | Creación de entradas con selección de etiqueta (5 categorías), listado cronológico, eliminación |
| **Actividades** (`exercises_screen`) | Tareas asignadas por el psicólogo, ejercicios de respiración animados (4-7-8, caja, 4-4-4), relajación guiada paso a paso, apertura de URLs externas, subida de evidencia textual |
| **Registro emocional** (`emotion_record_screen`) | Wizard de 4 pasos: selección de emoción (10 opciones), intensidad (1-10), causa, comentario |
| **Citas** (`appointments_patient_screen`) | Lista de citas agendadas con fecha, hora, modalidad y estado |
| **Recursos** (`resources_screen`) | Material terapéutico asignado por el psicólogo (enlaces, videos, lecturas) |

### Módulo del psicólogo (`lib/screens/psychologist/`)

| Pantalla | Funcionalidades |
|---|---|
| **Dashboard** (`dashboard_psychologist`) | Resumen de pacientes, alertas pendientes, citas próximas, acciones rápidas |
| **Pacientes** (`patients_list_screen`) | Lista de pacientes vinculados con diagnóstico y estado de tratamiento |
| **Detalle del paciente** (`patient_detail_screen`) | Información completa, edición de diagnóstico (con plantillas), acciones rápidas (Chat, Emociones, Actividades, Notas) |
| **Citas** (`appointments_screen`) | CRUD completo de citas, selección de paciente, modalidad, fecha/hora |
| **Chat** (`chat_patient_screen`) | Mensajería en tiempo real con un paciente específico |
| **Historial emocional** (`emotion_history_screen`) | Gráfico y distribución de emociones del paciente a lo largo del tiempo |
| **Crear tarea** (`create_task_screen`) | Formulario completo para asignar actividades terapéuticas (tipo, preset, URL, fecha límite, evidencia requerida) |
| **Tareas del paciente** (`patient_tasks_screen`) | Vista de tareas asignadas con estado de revisión |
| **Notas de sesión** (`session_notes_screen`) | Documentación clínica (observaciones, evolución, acuerdos, metas, comentarios) |
| **Alertas** (`alerts_screen`) | Alertas entrantes de pacientes (solicitudes de ayuda, inactividad) |
| **Vincular paciente** (`link_patient_screen`) | Ingreso de código de 6 dígitos para vincular un paciente |
| **Perfil** (`psychologist_profile_screen`) | Datos del perfil, cantidad de pacientes vinculados |

### Módulo de servicios (`lib/services/`)

| Servicio | Funcionalidades |
|---|---|
| **NotificationService** | Inicialización de FCM, solicitud de permisos, registro y actualización de token en Firestore |
| **CacheService** | Caché de usuario para login offline, caché de mensajes del chat (máx. 50 por usuario), caché del ánimo diario |
| **ApiService** | Obtención de quotes inspiracionales desde zenquotes.io |
| **ConnectivityService** | Verificación de conectividad a internet (DNS lookup a google.com con timeout de 3s) |
| **DatabaseSetup** | Inicialización del marcador de setup en Firestore |

---

## 6. Pantallas y navegación

### Tabla de rutas

| Ruta | Widget | Rol | Argumentos |
|---|---|---|---|
| `/splash` | `SplashScreen` | Todos | — |
| `/login-student` | `LoginScreen(role: 'patient')` | Paciente | — |
| `/login-parent` | `LoginScreen(role: 'psychologist')` | Psicólogo | — |
| `/home-patient` | `HomePatientScreen` | Paciente | — |
| `/chat-therapist` | `ChatTherapistScreen` | Paciente | — |
| `/profile-patient` | `ProfilePatientScreen` | Paciente | — |
| `/diary` | `DiaryScreen` | Paciente | — |
| `/exercises` | `ExercisesScreen` | Paciente | — |
| `/tasks` | `ExercisesScreen` (alias) | Paciente | — |
| `/emotion-record` | `EmotionRecordScreen` | Paciente | — |
| `/appointments-patient` | `AppointmentsPatientScreen` | Paciente | — |
| `/resources` | `ResourcesScreen` | Paciente | — |
| `/dashboard-psychologist` | `DashboardPsychologist` | Psicólogo | — |
| `/patients-list` | `PatientsListScreen` | Psicólogo | — |
| `/appointments` | `AppointmentsScreen` | Psicólogo | — |
| `/psychologist-profile` | `PsychologistProfileScreen` | Psicólogo | — |
| `/psychologist-alerts` | `PsychologistAlertsScreen` | Psicólogo | — |
| `/link-patient` | `LinkPatientScreen` | Psicólogo | — |
| `/patient-detail` | `PatientDetailScreen` | Psicólogo | `patientId` |
| `/chat-patient` | `ChatPatientScreen` | Psicólogo | `patientId`, `patientName` |
| `/patient-emotions` | `EmotionHistoryScreen` | Psicólogo | `patientId`, `patientName` |
| `/create-task` | `CreateTaskScreen` | Psicólogo | `patientId?`, `patientName?` |
| `/patient-tasks` | `PatientTasksScreen` | Psicólogo | `patientId`, `patientName` |
| `/session-notes` | `SessionNotesScreen` | Psicólogo | `patientId`, `patientName` |
| `/appointment-detail` | `AppointmentDetailScreen` | Psicólogo | `appointmentId` |

### Diagrama de navegación del paciente

```
Splash ──► Login (patient) ──► Dashboard
                                  ├──► Chat
                                  ├──► Diario
                                  ├──► Actividades (ejercicios)
                                  │      ├── Respiración
                                  │      ├── Relajación
                                  │      └── URL externa
                                  ├──► Recursos
                                  ├──► Registro emocional
                                  ├──► Citas
                                  └──► Perfil
```

### Diagrama de navegación del psicólogo

```
Splash ──► Login (psychologist) ──► Dashboard
                                       ├──► Pacientes
                                       │      └──► Detalle paciente
                                       │             ├──► Chat
                                       │             ├──► Historial emocional
                                       │             ├──► Crear tarea
                                       │             ├──► Tareas del paciente
                                       │             └──► Notas de sesión
                                       ├──► Vincular paciente
                                       ├──► Citas
                                       │      └──► Detalle cita
                                       ├──► Alertas
                                       └──► Perfil
```

---

## 7. Modelos de datos

### Colecciones de Firestore

```
bridgemind-e8d53 (Firestore)
│
├── users/{uid}
│   ├── role: "patient" | "psychologist"
│   ├── email: string
│   ├── firstName: string
│   ├── lastName: string
│   ├── displayName: string
│   ├── createdAt: timestamp
│   ├── psychologistId?: string (UID del psicólogo vinculado)
│   ├── linkCode?: string (código de 6 dígitos)
│   ├── diagnosis?: string
│   ├── treatmentStatus?: "active" | "inactive" | "discharged" | "on_hold"
│   ├── treatmentGoals?: string
│   ├── lastEmotionDate?: string (key "yyyy-M-d")
│   └── fcmToken?: string
│
├── emotion_records/{patientId}_{dateKey}
│   ├── patientId: string
│   ├── psychologistId: string
│   ├── emotion: string (10 opciones en español)
│   ├── intensity: int (1-10)
│   ├── trigger: string
│   ├── comment: string
│   ├── timestamp: timestamp
│   └── date: string (formato "yyyy-M-d")
│
├── journal_entries/{autoId}
│   ├── patientId: string
│   ├── psychologistId: string
│   ├── text: string
│   ├── sessionTag: string (5 categorías)
│   ├── tagIndex: int
│   └── timestamp: timestamp
│
├── tasks/{autoId}
│   ├── patientId: string
│   ├── psychologistId: string
│   ├── title: string
│   ├── description: string
│   ├── type: "breathing" | "relaxation" | "video" | "audio" | "reading" | "custom"
│   ├── preset?: string (clave del template)
│   ├── url?: string
│   ├── notes?: string
│   ├── status: "pending" | "in_progress" | "completed"
│   ├── evidence: boolean
│   ├── reviewed: boolean
│   ├── dueDate?: timestamp
│   ├── createdAt: timestamp
│   └── completedAt?: timestamp
│   │
│   └── evidences/{autoId} (subcolección)
│       ├── patientId: string
│       ├── note: string (texto de evidencia)
│       ├── type: "text"
│       └── uploadedAt: timestamp
│
├── appointments/{autoId}
│   ├── psychologistId: string
│   ├── patientId: string
│   ├── patientName: string
│   ├── dateTime: timestamp
│   ├── modality: "presencial" | "online"
│   ├── observations: string
│   ├── status: "scheduled" | "completed" | "cancelled"
│   └── createdAt: timestamp
│
├── session_notes/{autoId}
│   ├── patientId: string
│   ├── psychologistId: string
│   ├── observations: string
│   ├── evolution: string
│   ├── agreements: string
│   ├── goals: string
│   ├── clinicalComments: string
│   └── createdAt: timestamp
│
├── messages/{compositeId}
│   ├── participants: [uid1, uid2] (ordenados)
│   ├── createdAt: timestamp
│   ├── lastMessage: string
│   └── lastMessageAt: timestamp
│   │
│   └── chat/{autoId} (subcolección)
│       ├── senderId: string
│       ├── content: string
│       ├── type: "text"
│       ├── timestamp: timestamp
│       └── read: boolean
│
├── alerts/{autoId}
│   ├── patientId: string
│   ├── psychologistId: string
│   ├── type: "help_request" | "inactivity" | "task_overdue" | "critical_emotion"
│   ├── message: string
│   ├── read: boolean
│   └── timestamp: timestamp
│
├── notifications/{autoId}
│   ├── targetUid: string
│   ├── senderUid: string
│   ├── type: string
│   ├── title: string
│   ├── body: string
│   ├── data?: map
│   ├── read: boolean
│   └── createdAt: timestamp
│
├── link_codes/{6-digit-code}
│   ├── patientId: string (se completa al ser reclamado)
│   └── createdAt: timestamp
│
├── resources/{autoId}
│   ├── patientId: string
│   ├── psychologistId: string
│   ├── title: string
│   ├── description: string
│   ├── url: string
│   ├── type: "video" | "audio" | "reading" | "website" | "document" | "other"
│   └── createdAt: timestamp
│
└── _setup/v1 (colección interna)
    ├── initialized: true
    └── timestamp: timestamp
```

---

## 8. Servicios Firebase utilizados

### Firebase Authentication

-   **Método**: Email/Password
-   **Uso**: Registro e inicio de sesión de pacientes y psicólogos
-   **Flujo**: `createUserWithEmailAndPassword()` para registro, `signInWithEmailAndPassword()` para login
-   **Persistencia**: La sesión se mantiene mediante Firebase Auth (token refresh automático)

### Cloud Firestore

Base de datos principal de la aplicación con las siguientes características:

-   **12 colecciones principales** + 2 subcolecciones
-   **18 índices compuestos** para consultas eficientes
-   **Reglas de seguridad** granulares por colección y rol
-   **Actualizaciones en tiempo real** mediante `snapshots()` (StreamBuilder)
-   **Soporte offline** limitado (caché de Firestore SDK en Android/iOS)

### Firebase Cloud Messaging

-   Registro de tokens FCM por usuario
-   Almacenamiento del token en `users/{uid}.fcmToken`
-   Escucha de refresco de tokens
-   **Nota**: Actualmente solo se registra el token; no se implementó el envío de notificaciones push desde el servidor

---

## 9. Casos de uso identificables

### CU-01: Registro de nuevo usuario
**Actor**: Paciente / Psicólogo  
**Flujo**: 
1. El usuario selecciona su rol en la pantalla de splash
2. Completa el formulario de registro (nombre, apellido, email, contraseña)
3. El sistema crea la cuenta en Firebase Auth
4. El sistema crea el documento del usuario en Firestore con el rol seleccionado
5. El sistema redirige al dashboard correspondiente

### CU-02: Inicio de sesión
**Actor**: Paciente / Psicólogo  
**Flujo**: 
1. El usuario ingresa email y contraseña
2. El sistema verifica conectividad
3. Si hay conexión: autentica contra Firebase Auth, carga perfil desde Firestore, almacena en caché
4. Si no hay conexión: busca credenciales en caché local
5. Redirige al dashboard según el rol

### CU-03: Registro emocional diario
**Actor**: Paciente  
**Flujo**:
1. El sistema detecta que el paciente no ha registrado su emoción hoy
2. Redirige al wizard de 4 pasos
3. El paciente selecciona emoción, intensidad, causa y (opcional) comentario
4. El sistema guarda el registro con clave compuesta `{uid}_{dateKey}`
5. El sistema actualiza `lastEmotionDate` en el perfil del paciente

### CU-04: Solicitar ayuda al psicólogo
**Actor**: Paciente  
**Flujo**:
1. El paciente pulsa "Solicitar ayuda" en el dashboard
2. El sistema verifica que el paciente tenga un psicólogo vinculado
3. El sistema crea un documento en la colección `alerts` con tipo `help_request`
4. El psicólogo ve la alerta en su dashboard y en la pantalla de alertas

### CU-05: Asignar actividad terapéutica
**Actor**: Psicólogo  
**Flujo**:
1. El psicólogo accede a "Crear tarea" desde el detalle del paciente
2. Completa el formulario: título, descripción, tipo, preset, URL, fecha límite, evidencia requerida
3. El sistema crea un documento en la colección `tasks`
4. El paciente ve la nueva actividad en su lista "Por completar"

### CU-06: Completar actividad terapéutica
**Actor**: Paciente  
**Flujo**:
1. El paciente pulsa sobre una actividad pendiente
2. Si es de respiración/relajación: se abre la pantalla de ejercicio interactivo
3. Si es de tipo URL: se abre el enlace externo
4. Si es personalizada: se muestra el detalle con opción "Marcar completada"
5. Al completar, el sistema actualiza `status → completed` y `completedAt`
6. Si requiere evidencia: se ofrece subir una nota textual

### CU-07: Vincular paciente con psicólogo
**Actor**: Psicólogo  
**Flujo**:
1. El paciente genera un código de 6 dígitos desde su perfil
2. El psicólogo ingresa el código en la pantalla "Vincular paciente"
3. El sistema valida el código contra la colección `link_codes`
4. El sistema actualiza el campo `psychologistId` del paciente
5. El sistema limpia el código usado

### CU-08: Agendar cita
**Actor**: Psicólogo  
**Flujo**:
1. El psicólogo accede a "Agendar cita"
2. Selecciona el paciente, fecha, hora, modalidad y (opcional) observaciones
3. El sistema crea el documento en la colección `appointments`
4. El paciente ve la cita en su lista de citas y en el dashboard

### CU-09: Chat paciente-psicólogo
**Actor**: Paciente / Psicólogo  
**Flujo**:
1. Cualquier parte inicia el chat
2. El sistema busca o crea un documento de chat con ID compuesto (ambos UIDs ordenados)
3. Los mensajes se almacenan en la subcolección `messages/{chatId}/chat`
4. Ambos ven los mensajes en tiempo real mediante StreamBuilder

### CU-10: Documentar nota de sesión
**Actor**: Psicólogo  
**Flujo**:
1. El psicólogo accede a "Notas de sesión" desde el detalle del paciente
2. Completa los campos: observaciones, evolución, acuerdos, metas, comentarios clínicos
3. El sistema guarda en la colección `session_notes`
4. El historial muestra todas las notas anteriores ordenadas por fecha

---

## 10. Diagramas UML derivados del código

### Diagrama de clases (Modelos)

```
┌───────────────┐       ┌──────────────────┐       ┌──────────────────┐
│   AppUser     │       │  EmotionRecord   │       │  JournalEntry    │
├───────────────┤       ├──────────────────┤       ├──────────────────┤
│ - id:String   │       │ - id:String      │       │ - id:String      │
│ - role:String │       │ - patientId      │       │ - patientId      │
│ - email       │       │ - emotion:String │       │ - text:String    │
│ - firstName   │       │ - intensity:int  │       │ - sessionTag     │
│ - lastName    │       │ - trigger:String │       │ - tagIndex:int   │
│ - displayName │       │ - comment:String │       │ - timestamp      │
│ - createdAt   │       │ - timestamp      │       └──────────────────┘
│ - psychologistId│      │ - date:String   │
│ - linkCode    │       └──────────────────┘
│ - diagnosis   │
│ - treatment*  │       ┌──────────────────┐       ┌──────────────────┐
│ - fcmToken    │       │  TherapyTask     │       │  Appointment     │
└───────────────┘       ├──────────────────┤       ├──────────────────┤
                        │ - id             │       │ - id             │
┌───────────────┐       │ - patientId      │       │ - patientId      │
│   Alert       │       │ - psychologistId │       │ - psychologistId │
├───────────────┤       │ - title          │       │ - dateTime       │
│ - id          │       │ - description    │       │ - modality       │
│ - patientId   │       │ - type           │       │ - status         │
│ - psychologistId│      │ - preset         │       │ - observations   │
│ - type        │       │ - url            │       │ - createdAt      │
│ - message     │       │ - status         │       └──────────────────┘
│ - read        │       │ - evidence (bool)│
│ - timestamp   │       │ - reviewed       │       ┌──────────────────┐
└───────────────┘       │ - dueDate        │       │  SessionNote     │
                        │ - createdAt      │       ├──────────────────┤
┌───────────────┐       │ - completedAt    │       │ - id             │
│   ChatMessage │       ├──────────────────┤       │ - patientId      │
├───────────────┤       │  evidences[]     │──┐    │ - observations   │
│ - id          │       └──────────────────┘  │    │ - evolution      │
│ - senderId    │                              │    │ - agreements     │
│ - content     │       ┌──────────────────┐   │    │ - goals          │
│ - type        │       │  TaskEvidence    │◄──┘    │ - clinicalCmts   │
│ - timestamp   │       ├──────────────────┤       │ - createdAt      │
│ - read        │       │ - patientId      │       └──────────────────┘
└───────────────┘       │ - note           │
                        │ - type: "text"   │
                        │ - uploadedAt     │
                        └──────────────────┘
```

### Diagrama de flujo de autenticación

```
                    ┌───────────────┐
                    │  App Launch   │
                    └───────┬───────┘
                            │
                    ┌───────▼───────┐
                    │  SplashScreen │
                    │  (Animación)  │
                    └───────┬───────┘
                            │
                    ┌───────▼───────┐
                    │  ¿Usuario    │
                    │  autenticado?│
                    └───────┬───────┘
                         /     \
                       Sí       No
                       │         │
               ┌───────▼──┐  ┌──▼────────┐
               │  Leer    │  │ Selección │
               │  rol     │  │ de rol    │
               │ Firestore│  └──┬────┬───┘
               └────┬─────┘    /     \
                   / \      paciente psicólogo
                patient psych   │       │
                  │      │   ┌──▼──┐ ┌──▼──────┐
           ┌──────▼┐ ┌──▼──┐│Login│ │ Login   │
           │Patient│ │Psyc ││(rol │ │(rol     │
           │Home   │ │Home ││patient)│psych)   │
           └───────┘ └─────┘└─────┘ └─────────┘
```

### Diagrama de componentes (arquitectura)

```
┌────────────────────────────────────────────────────┐
│                    Flutter App                      │
├─────────────┬──────────────┬───────────────────────┤
│  Screens    │   Services   │      ViewModels       │
│  (UI)       │  (Lógica)    │     (Provider)        │
├─────────────┼──────────────┼───────────────────────┤
│             │              │                       │
│  patient/   │ CacheService │ QuotesViewModel       │
│  psycholog/ │ ApiService   │                       │
│  auth/      │ Connectivity │                       │
│  splash     │ Notification │                       │
│             │ DatabaseSetup│                       │
├─────────────┴──────────────┴───────────────────────┤
│              Firebase SDK (Capa de datos)            │
├─────────────┬──────────────┬───────────────────────┤
│ Firebase    │ Cloud        │ Firebase Cloud         │
│ Auth        │ Firestore    │ Messaging (FCM)        │
│ (email/pass)│ (NoSQL DB)   │ (push tokens)          │
└─────────────┴──────────────┴───────────────────────┘
```

---

## 11. Requerimientos funcionales y no funcionales

### Requerimientos funcionales

| ID | Requerimiento | Módulo | Prioridad |
|---|---|---|---|
| RF-01 | El sistema debe permitir el registro de pacientes y psicólogos con email y contraseña | Autenticación | Alta |
| RF-02 | El sistema debe autenticar usuarios mediante email y contraseña | Autenticación | Alta |
| RF-03 | El sistema debe permitir al paciente registrar su estado emocional diario (emoción, intensidad, causa) | Paciente | Alta |
| RF-04 | El sistema debe mostrar al paciente un dashboard con información relevante (saludo, emoción del día, citas, acciones rápidas) | Paciente | Alta |
| RF-05 | El sistema debe permitir al paciente solicitar ayuda urgente a su psicólogo | Paciente | Alta |
| RF-06 | El sistema debe permitir al paciente escribir entradas en un diario terapéutico con etiquetas | Paciente | Media |
| RF-07 | El sistema debe mostrar al paciente las actividades terapéuticas asignadas por su psicólogo | Paciente | Alta |
| RF-08 | El sistema debe ejecutar ejercicios de respiración y relajación guiados dentro de la app | Paciente | Alta |
| RF-09 | El sistema debe permitir al paciente subir evidencia textual de las actividades completadas | Paciente | Media |
| RF-10 | El sistema debe permitir al paciente chatear en tiempo real con su psicólogo | Paciente | Alta |
| RF-11 | El sistema debe mostrar al paciente sus citas agendadas con fecha, hora y modalidad | Paciente | Alta |
| RF-12 | El sistema debe permitir al paciente generar y compartir un código de vinculación | Paciente | Alta |
| RF-13 | El sistema debe mostrar al psicólogo un dashboard con resumen de pacientes, alertas y citas | Psicólogo | Alta |
| RF-14 | El sistema debe permitir al psicólogo listar y ver detalle de sus pacientes vinculados | Psicólogo | Alta |
| RF-15 | El sistema debe permitir al psicólogo asignar actividades terapéuticas a los pacientes | Psicólogo | Alta |
| RF-16 | El sistema debe permitir al psicólogo agendar citas con selección de modalidad | Psicólogo | Alta |
| RF-17 | El sistema debe permitir al psicólogo documentar notas de sesión clínica | Psicólogo | Media |
| RF-18 | El sistema debe mostrar al psicólogo el historial emocional del paciente | Psicólogo | Media |
| RF-19 | El sistema debe permitir al psicólogo vincular pacientes mediante código de 6 dígitos | Psicólogo | Alta |
| RF-20 | El sistema debe mostrar al psicólogo las alertas entrantes de sus pacientes | Psicólogo | Alta |
| RF-21 | El sistema debe permitir la comunicación bidireccional en tiempo real (chat) | Ambos | Alta |
| RF-22 | El sistema debe marcar las alertas como leídas cuando el psicólogo las revisa | Psicólogo | Media |

### Requerimientos no funcionales

| ID | Requerimiento | Descripción |
|---|---|---|
| RNF-01 | Multiplataforma | La aplicación debe funcionar en Android, iOS, Web, macOS y Windows (Flutter) |
| RNF-02 | Tiempo real | Las actualizaciones de datos deben reflejarse en menos de 2 segundos (StreamBuilder) |
| RNF-03 | Seguridad | El acceso a los datos debe estar protegido por reglas de Firestore |
| RNF-04 | Autenticación | Todas las operaciones requieren autenticación previa |
| RNF-05 | Offline parcial | El login debe funcionar sin conexión a internet mediante caché local |
| RNF-06 | Plan gratuito | La aplicación debe funcionar completamente dentro del plan Spark de Firebase |
| RNF-07 | Idioma | Toda la interfaz de usuario debe estar en español |
| RNF-08 | Diseño consistente | Paleta de colores unificada (verde salvia, morado oscuro, blanco) |
| RNF-09 | Sin almacenamiento de archivos | No debe utilizar Firebase Storage (limitación del plan Spark) |
| RNF-10 | Accesibilidad | Tamaños de fuente y contraste adecuados para lectura en dispositivos móviles |

---

## 12. Flujo de autenticación

### 1. Inicio de la aplicación

```
App Launch
    │
    ├── Firebase.initializeApp()
    │
    ├── NotificationService.initialize()
    │      ├── FirebaseMessaging.requestPermission()
    │      ├── FirebaseMessaging.getToken() → save to users/{uid}.fcmToken
    │      └── FirebaseMessaging.onTokenRefresh → update Firestore
    │
    └── runApp(BridgeMindApp())
           │
           └── initialRoute: '/splash'
```

### 2. Pantalla de Splash

```
SplashScreen.initState()
    │
    └── _checkExistingSession()
           │
           ├── FirebaseAuth.instance.currentUser
           │      │
           │      ├── null → Mostrar botones "Soy paciente" / "Soy psicólogo"
           │      │            │
           │      │            └── _selectRole(role)
           │      │                   │
           │      │                   └── LoginScreen(role: role)
           │      │
           │      └── user exists → Firestore users/{uid}.get()
           │              │
           │              ├── role == 'patient' → /home-patient
           │              ├── role == 'psychologist' → /dashboard-psychologist
           │              └── role == null → Mostrar botones de rol
           │
```

### 3. LoginScreen

```
LoginScreen (role: 'patient' | 'psychologist')
    │
    ├── Modo Inicio de Sesión (default)
    │      │
    │      └── _submit() → CacheService.login()
    │             │
    │             ├── ConnectivityService.isConnected()
    │             │      │
    │             │      ├── false → CachedUser.email == email?
    │             │      │              ├── Sí → _navigateByRole(role)
    │             │      │              └── No → Error "Sin internet"
    │             │      │
    │             │      └── true → FirebaseAuth.signInWithEmailAndPassword()
    │             │                     │
    │             │                     ├── Error → Mostrar mensaje amigable
    │             │                     └── Success → Firestore users/{uid}.get()
    │             │                                     │
    │             │                                     └── CacheService.saveUser()
    │             │                                         _navigateByRole(role)
    │             │
    └── Modo Registro
           │
           └── _registerWithEmailAndPassword()
                  │
                  ├── FirebaseAuth.createUserWithEmailAndPassword()
                  ├── Firestore users/{uid}.set({role, email, firstName, ...})
                  └── _navigateByRole(role)
```

### 4. Navegación por rol

```
CacheService._navigateByRole(context, role)
    │
    ├── role == 'patient' → Navigator.pushReplacementNamed('/home-patient')
    └── role == 'psychologist' → Navigator.pushReplacementNamed('/dashboard-psychologist')
```

### 5. Cierre de sesión

```
HomePatientScreen._signOut()
    │
    ├── FirebaseAuth.instance.signOut()
    └── Navigator.pushReplacementNamed('/splash')
```

---

## 13. Configuración e instalación

### Requisitos previos

-   Flutter SDK >=3.0.0
-   Dart SDK >=3.0.0
-   Node.js (para Firebase CLI)
-   Firebase CLI >=15.0.0
-   Una cuenta de Google (para Firebase Console)
-   Un proyecto de Firebase creado

### Paso 1: Clonar el repositorio

```bash
git clone https://github.com/montenegroim97-create/appmovil.git
cd appmovil
```

### Paso 2: Configurar Firebase

1.  Ve a [Firebase Console](https://console.firebase.google.com/)
2.  Selecciona o crea un proyecto (ID: `bridgemind-e8d53`)
3.  Habilita los siguientes servicios:
    -   **Authentication** → Método de inicio de sesión → Email/Contraseña
    -   **Cloud Firestore** → Crear base de datos (modo producción)
    -   **Cloud Messaging** → (opcional, para notificaciones push)

### Paso 3: Configurar archivos de Firebase

```bash
# Iniciar sesión en Firebase CLI
firebase login

# Seleccionar el proyecto
firebase use bridgemind-e8d53

# Desplegar reglas de Firestore
firebase deploy --only firestore:rules

# Desplegar índices de Firestore
firebase deploy --only firestore:indexes
```

### Paso 4: Configurar la aplicación Flutter

```bash
# Obtener dependencias
flutter pub get

# (Opcional) Regenerar configuración Firebase para cada plataforma
dart run flutterfire_cli configure
```

### Paso 5: Ejecutar la aplicación

```bash
# Para desarrollo
flutter run

# Para Android
flutter run -d android

# Para iOS
flutter run -d ios

# Para web
flutter run -d chrome

# Limpiar y reconstruir
flutter clean && flutter pub get && flutter run
```

### Variables de entorno / Configuración

La configuración de Firebase está hardcodeada en `lib/firebase_options.dart` (generado automáticamente por FlutterFire). No requiere variables de entorno adicionales.

### Archivos de configuración importantes

| Archivo | Propósito |
|---|---|
| `firebase.json` | Configuración del proyecto Firebase |
| `firestore.rules` | Reglas de seguridad de Firestore |
| `firestore.indexes.json` | Índices compuestos de Firestore |
| `pubspec.yaml` | Dependencias Dart/Flutter |
| `analysis_options.yaml` | Reglas de lint |
| `lib/firebase_options.dart` | Configuración Firebase por plataforma |

### Solución de problemas comunes

| Problema | Solución |
|---|---|
| `PERMISSION_DENIED` en Firestore | Desplegar reglas actualizadas: `firebase deploy --only firestore:rules` |
| Error de compilación | `flutter clean && flutter pub get` |
| Google Services JSON no encontrado | Regenerar con FlutterFire CLI o descargar desde Firebase Console |
| URLs no se abren | Verificar que el dispositivo tenga una app que maneje el esquema de la URL |

---

## 14. Posibles mejoras futuras

### Corto plazo (1-3 meses)

| Mejora | Impacto | Complejidad |
|---|---|---|
| **Notificaciones push funcionales** | Alto | Media |
| Implementar envío real de notificaciones FCM desde el servidor o mediante Firebase Functions para alertar al psicólogo cuando un paciente solicita ayuda | | |
| **Pruebas unitarias y de widget** | Alto | Media |
| Implementar tests con `flutter_test` y `mockito` para cubrir al menos los servicios críticos (autenticación, escritura Firestore, modelos) | | |
| **Modo offline completo** | Alto | Alta |
| Habilitar `FirestoreSettings.persistenceEnabled` para caché offline de datos, no solo del login | | |
| **Capa de repositorio** | Medio | Alta |
| Abstraer el acceso a Firestore detrás de una interfaz Repository para facilitar testing y futuros cambios de backend | | |

### Mediano plazo (3-6 meses)

| Mejora | Impacto | Complejidad |
|---|---|---|
| **Panel de analytics para psicólogos** | Alto | Alta |
| Dashboard con gráficos de progreso del paciente: adherencia a actividades, evolución emocional, cumplimiento de citas | | |
| **Recordatorios automáticos** | Alto | Media |
| Notificaciones programadas para recordar al paciente: registro emocional diario, actividades pendientes, citas próximas | | |
| **Sistema de reportes PDF** | Medio | Alta |
| Exportar historial emocional, notas de sesión y actividades completadas en formato PDF para el psicólogo | | |
| **Autenticación biométrica** | Medio | Baja |
| Agregar Face ID / Touch ID / huella digital como segundo factor de autenticación | | |

### Largo plazo (6-12 meses)

| Mejora | Impacto | Complejidad |
|---|---|---|
| **Video-llamadas integradas** | Alto | Muy alta |
| Incorporar videollamadas seguras dentro de la app usando WebRTC o Agora SDK | | |
| **IA para análisis emocional** | Alto | Alta |
| Usar la API de Gemini (ya incluida como dependencia) para analizar patrones emocionales y sugerir actividades | | |
| **Múltiples psicólogos por paciente** | Medio | Alta |
| Soporte para que un paciente tenga varios especialistas asignados (psicólogo, psiquiatra, terapeuta ocupacional) | | |
| **Internacionalización (i18n)** | Medio | Media |
| Soporte multilingüe comenzando con inglés y portugués, usando `flutter_localizations` y `ARB` files | | |
| **Modo oscuro** | Bajo | Baja |
| Implementar tema oscuro siguiendo Material 3 con alternancia manual y automática según preferencia del sistema | | |

---

> **Bridge Mind** — Proyecto académico desarrollado con Flutter y Firebase.
>
> Documentación generada a partir del análisis estático del código fuente.
