// skulls.dart
import 'dart:math';

enum Tipo { Rey, Campesino, Enamorado, Sacerdote, Criminal, Vacio }

class Carta {
  Tipo arriba;
  Tipo abajo;
  Carta(this.arriba, this.abajo);
}

// --- FUNCIÓN PRINCIPAL DE CÁLCULO ---
int calcularPuntaje(List<List<Carta>> piramide) {
  int totalJuego = 0;
  // Para redención: llevar registro de criminales ya redimidos
  Set<String> criminalesRedimidos = {};

  for (int f = 0; f < piramide.length; f++) {
    for (int c = 0; c < piramide[f].length; c++) {
      Carta carta = piramide[f][c];

      // --- REY EN NIVEL SUPERIOR (Arriba) ---
      if (carta.arriba == Tipo.Rey) {
        // Comprobar si el rey es asesinado por criminales vecinos
        int criminalesVecinos = _contarCriminalesVecinos(piramide, f, c, 'arriba');
        if (criminalesVecinos >= 2) {
          // La carta se voltea y queda vacía en ambas partes
          piramide[f][c].arriba = Tipo.Vacio;
          piramide[f][c].abajo = Tipo.Vacio;
        } else {
          int puntos = 0;
          puntos += _contarOcupadosEnFila(piramide, f, soloAbajo: true);
          puntos += _contarRestoPiramide(piramide, f + 1);
          totalJuego += puntos;
        }
      }

      // --- REY EN NIVEL INFERIOR (Abajo) ---
      if (carta.abajo == Tipo.Rey) {
        int criminalesVecinos = _contarCriminalesVecinos(piramide, f, c, 'abajo');
        if (criminalesVecinos >= 2) {
          piramide[f][c].arriba = Tipo.Vacio;
          piramide[f][c].abajo = Tipo.Vacio;
        } else {
          int puntos = 0;
          puntos += _contarRestoPiramide(piramide, f + 1);
          totalJuego += puntos;
        }
      }

      // --- SACERDOTE EN ARRIBA ---
      if (carta.arriba == Tipo.Sacerdote) {
        totalJuego += _puntosSacerdote(piramide, f, c, true, criminalesRedimidos);
      }
      // --- SACERDOTE EN ABAJO ---
      if (carta.abajo == Tipo.Sacerdote) {
        totalJuego += _puntosSacerdote(piramide, f, c, false, criminalesRedimidos);
      }
      // --- CRIMINAL nunca puntúa por sí mismo ---
      // No suma nada
    }
  }
  // Agregar puntos por Enamorados (pares máximos adyacentes)
  totalJuego += _calcularPuntajeEnamorados(piramide);

  // Agregar puntos por Campesinos: +2 por cada Campesino que esté en
  // una fila estrictamente por encima (f menor) que la fila del Rey más
  // alta (es decir, por encima de todos los reyes). Si no hay reyes,
  // no puntúan.
  totalJuego += _puntajeCampesinos(piramide);

  return totalJuego;
}

// --- Enamorados: emparejamientos máximos ---
class Coordenada {
  final int f;
  final int c;
  final String parte; // 'arriba' o 'abajo'
  Coordenada(this.f, this.c, this.parte);
}

int _calcularPuntajeEnamorados(List<List<Carta>> piramide) {
  List<Coordenada> solteros = [];
  for (int f = 0; f < piramide.length; f++) {
    for (int c = 0; c < piramide[f].length; c++) {
      if (piramide[f][c].arriba == Tipo.Enamorado) solteros.add(Coordenada(f, c, 'arriba'));
      if (piramide[f][c].abajo == Tipo.Enamorado) solteros.add(Coordenada(f, c, 'abajo'));
    }
  }

  int maxParejas = _buscarMaximoParejas(piramide, solteros, 0, <int>{});
  return maxParejas * 6;
}

int _buscarMaximoParejas(List<List<Carta>> piramide, List<Coordenada> personas, int indice, Set<int> emparejados) {
  if (indice >= personas.length) return 0;

  if (emparejados.contains(indice)) {
    return _buscarMaximoParejas(piramide, personas, indice + 1, emparejados);
  }

  int mejorResultado = _buscarMaximoParejas(piramide, personas, indice + 1, emparejados);

  Coordenada yo = personas[indice];

  for (int j = indice + 1; j < personas.length; j++) {
    if (!emparejados.contains(j)) {
      Coordenada candidato = personas[j];
      if (_sonVecinos(piramide, yo, candidato)) {
        Set<int> nuevosEmparejados = Set.from(emparejados);
        nuevosEmparejados.add(indice);
        nuevosEmparejados.add(j);

        int resultado = 1 + _buscarMaximoParejas(piramide, personas, indice + 1, nuevosEmparejados);
        mejorResultado = max(mejorResultado, resultado);
      }
    }
  }

  return mejorResultado;
}

// --- SISTEMA DE VECINDAD ---
bool _sonVecinos(List<List<Carta>> piramide, Coordenada a, Coordenada b) {
  // 1. Misma carta
  if (a.f == b.f && a.c == b.c) return true;

  // 2. Lateral (Misma fila) - deben ser la misma parte (arriba-arriba o abajo-abajo)
  if (a.f == b.f) {
    if ((a.c - b.c).abs() == 1) {
      return a.parte == b.parte;
    }
  }

  // 3. Vertical (Soporte): abajo-arriba entre filas consecutivas
  if (a.parte == 'abajo' && b.parte == 'arriba' && b.f == a.f + 1) {
    if (b.c == a.c || b.c == a.c + 1) return true;
  }
  if (b.parte == 'abajo' && a.parte == 'arriba' && a.f == b.f + 1) {
    if (a.c == b.c || a.c == b.c + 1) return true;
  }

  return false;
}

// Calcula puntos para un sacerdote en una posición (arriba/abajo)
int _puntosSacerdote(List<List<Carta>> piramide, int f, int c, bool esArriba, Set<String> criminalesRedimidos) {
  int puntos = 0;
  // Coordenada del sacerdote
  String parte = esArriba ? 'arriba' : 'abajo';
  Coordenada yo = Coordenada(f, c, parte);

  // Recorremos todo el tablero buscando criminales que sean vecinos
  for (int ff = 0; ff < piramide.length; ff++) {
    for (int cc = 0; cc < piramide[ff].length; cc++) {
      // arriba
      if (piramide[ff][cc].arriba == Tipo.Criminal) {
        Coordenada candidato = Coordenada(ff, cc, 'arriba');
        if (_sonVecinos(piramide, yo, candidato)) {
          String key = 'A-$ff-$cc';
          if (!criminalesRedimidos.contains(key)) {
            puntos += 2;
            criminalesRedimidos.add(key);
          }
        }
      }
      // abajo
      if (piramide[ff][cc].abajo == Tipo.Criminal) {
        Coordenada candidato = Coordenada(ff, cc, 'abajo');
        if (_sonVecinos(piramide, yo, candidato)) {
          String key = 'B-$ff-$cc';
          if (!criminalesRedimidos.contains(key)) {
            puntos += 2;
            criminalesRedimidos.add(key);
          }
        }
      }
    }
  }

  return puntos;
}

// --- FUNCIONES AUXILIARES ---

int _contarRestoPiramide(List<List<Carta>> piramide, int startRow) {
  int contador = 0;
  for (int i = startRow; i < piramide.length; i++) {
    for (Carta c in piramide[i]) {
      if (c.arriba != Tipo.Vacio && c.arriba != Tipo.Criminal && c.arriba != Tipo.Sacerdote && c.arriba != Tipo.Enamorado) contador++;
      if (c.abajo != Tipo.Vacio && c.abajo != Tipo.Criminal && c.abajo != Tipo.Sacerdote && c.abajo != Tipo.Enamorado) contador++;
    }
  }
  return contador;
}

int _contarOcupadosEnFila(List<List<Carta>> piramide, int filaIndex, {required bool soloAbajo}) {
  int contador = 0;
  for (Carta c in piramide[filaIndex]) {
    if (soloAbajo) {
      if (c.abajo != Tipo.Vacio && c.abajo != Tipo.Criminal && c.abajo != Tipo.Sacerdote && c.abajo != Tipo.Enamorado) contador++;
    } else {
      if (c.arriba != Tipo.Vacio && c.arriba != Tipo.Criminal && c.arriba != Tipo.Sacerdote && c.arriba != Tipo.Enamorado) contador++;
      if (c.abajo != Tipo.Vacio && c.abajo != Tipo.Criminal && c.abajo != Tipo.Sacerdote && c.abajo != Tipo.Enamorado) contador++;
    }
  }
  return contador;
}

int _puntajeCampesinos(List<List<Carta>> piramide) {
  // Encontrar la fila más alta (menor índice) donde haya un Rey
  int? minFilaRey;
  for (int f = 0; f < piramide.length; f++) {
    for (int c = 0; c < piramide[f].length; c++) {
      if (piramide[f][c].arriba == Tipo.Rey || piramide[f][c].abajo == Tipo.Rey) {
        if (minFilaRey == null || f < minFilaRey) minFilaRey = f;
      }
    }
  }

  if (minFilaRey == null) return 0; // no hay reyes -> no puntúan

  int puntos = 0;
  for (int f = 0; f < piramide.length; f++) {
    for (int c = 0; c < piramide[f].length; c++) {
      if (piramide[f][c].arriba == Tipo.Campesino && f < minFilaRey) puntos += 2;
      if (piramide[f][c].abajo == Tipo.Campesino && f < minFilaRey) puntos += 2;
    }
  }
  return puntos;
}

// Cuenta criminales vecinos para una posición dada (parte 'arriba' o 'abajo')
int _contarCriminalesVecinos(List<List<Carta>> piramide, int f, int c, String parte) {
  Coordenada centro = Coordenada(f, c, parte);
  int contador = 0;
  for (int ff = 0; ff < piramide.length; ff++) {
    for (int cc = 0; cc < piramide[ff].length; cc++) {
      if (piramide[ff][cc].arriba == Tipo.Criminal) {
        if (_sonVecinos(piramide, centro, Coordenada(ff, cc, 'arriba'))) contador++;
      }
      if (piramide[ff][cc].abajo == Tipo.Criminal) {
        if (_sonVecinos(piramide, centro, Coordenada(ff, cc, 'abajo'))) contador++;
      }
    }
  }
  return contador;
}