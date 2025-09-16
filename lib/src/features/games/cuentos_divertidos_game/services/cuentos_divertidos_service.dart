import '../models/cuento.dart';

class CuentosDivertidosService {
  static List<Cuento> obtenerCuentos() {
    return [
      Cuento(
        id: 1,
        titulo: "El León y el Ratón",
        contenido: [
          "Un día, un león dormía plácidamente en la selva cuando un pequeño ratón comenzó a correr por su cuerpo.",
          "El león despertó y atrapó al ratón con sus enormes garras. El ratón, temblando de miedo, le suplicó...",
          "Días después, el león quedó atrapado en una red de cazadores. El ratón, al oír sus rugidos, corrió a ayudarlo...",
          "Con sus pequeños dientes, el ratón roía las cuerdas hasta que el león quedó libre. Así, el pequeño ratón salvó al gran león.",
        ],
        preguntas: [
          Pregunta(
            id: 1,
            texto: "¿Quién despertó al león?",
            opciones: ["Un elefante", "Un ratón", "Un pájaro", "Un mono"],
            respuestaCorrecta: "Un ratón",
            puntos: 20,
          ),
          Pregunta(
            id: 2,
            texto: "¿Qué prometió el ratón al león?",
            opciones: [
              "Que sería su amigo",
              "Que lo ayudaría algún día",
              "Que le traería comida",
              "Que se iría lejos",
            ],
            respuestaCorrecta: "Que lo ayudaría algún día",
            puntos: 30,
          ),
        ],
        imagen:
            "https://img.freepik.com/vector-gratis/ilustracion-dibujos-animados-leon-raton_1308-51869.jpg",
        nivel: 1,
        grupoEdad: 1,
      ),
      Cuento(
        id: 2,
        titulo: "La Tortuga y la Liebre",
        contenido: [
          "Una liebre veloz se burlaba de la tortuga por su lentitud.",
          "La tortuga la desafió a una carrera. La liebre aceptó y salió disparada, pero decidió dormir una siesta.",
          "Mientras la liebre dormía, la tortuga avanzó sin detenerse y ganó la carrera.",
        ],
        preguntas: [
          Pregunta(
            id: 1,
            texto: "¿Por qué se burlaba la liebre de la tortuga?",
            opciones: [
              "Por su caparazón",
              "Por su lentitud",
              "Por su color",
              "Por su tamaño",
            ],
            respuestaCorrecta: "Por su lentitud",
            puntos: 20,
          ),
          Pregunta(
            id: 2,
            texto: "¿Qué hizo la liebre durante la carrera?",
            opciones: [
              "Tomó una siesta",
              "Corrió sin parar",
              "Ayudó a la tortuga",
              "Se perdió",
            ],
            respuestaCorrecta: "Tomó una siesta",
            puntos: 30,
          ),
        ],
        imagen:
            "https://img.freepik.com/vector-gratis/ilustracion-dibujos-animados-liebre-tortuga_1308-51866.jpg",
        nivel: 2,
        grupoEdad: 2,
      ),
      Cuento(
        id: 3,
        titulo: "El Zorro y las Uvas",
        contenido: [
          "Un zorro hambriento vio un racimo de uvas colgando de una parra alta.",
          "Intentó alcanzarlas varias veces, pero no pudo. Finalmente, se alejó diciendo que estaban verdes.",
        ],
        preguntas: [
          Pregunta(
            id: 1,
            texto: "¿Qué vio el zorro?",
            opciones: ["Un racimo de uvas", "Un conejo", "Un árbol", "Un río"],
            respuestaCorrecta: "Un racimo de uvas",
            puntos: 20,
          ),
          Pregunta(
            id: 2,
            texto: "¿Por qué no pudo comer las uvas?",
            opciones: [
              "Estaban muy altas",
              "No tenía hambre",
              "Eran pocas",
              "No le gustaban",
            ],
            respuestaCorrecta: "Estaban muy altas",
            puntos: 30,
          ),
        ],
        imagen:
            "https://img.freepik.com/vector-gratis/zorro-intentando-alcanzar-uvas-arbol_1308-51868.jpg",
        nivel: 2,
        grupoEdad: 2,
      ),
    ];
  }
}
