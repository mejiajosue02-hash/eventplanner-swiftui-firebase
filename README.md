# EventPlanner — Gestor de Eventos y Confirmación de Asistencia (RSVP)

- **Estudiante:** Carlos Josué Cienfuegos Mejía
- **Docente:** José Orlando Girón Barrera
- **Tecnologías:** Swift 5.9, SwiftUI, Arquitectura MVVM, Firebase Authentication, Cloud Firestore
- **Fecha de entrega:** 03 de diciembre de 2026

## Descripción del Proyecto
Aplicación nativa para iOS desarrollada en SwiftUI bajo el patrón arquitectónico **MVVM (Model-View-ViewModel)** e integrada con **Firebase**. Permite registrar usuarios, publicar eventos por categoría, filtrar actividades en tiempo real mediante `SnapshotListener` y gestionar confirmaciones de asistencia (`RSVP`) respetando la capacidad máxima mediante operaciones atómicas (`FieldValue.arrayUnion` / `arrayRemove`).

## Estructura del Repositorio
```text
eventplanner-swiftui-firebase/
├── EventPlanner/
│   ├── EventPlannerApp.swift
│   ├── Models/
│   │   ├── UserProfile.swift
│   │   └── Event.swift
│   ├── ViewModels/
│   │   ├── AuthViewModel.swift
│   │   └── EventsViewModel.swift
│   └── Views/
│       ├── AuthView.swift
│       ├── MainTabView.swift
│       ├── EventsFeedView.swift
│       ├── EventDetailView.swift
│       └── MyEventsView.swift
├── docs/
│   ├── Documentacion_Tecnica_EventPlanner.pdf
│   └── Presentacion_EventPlanner.pptx
└── README.md
