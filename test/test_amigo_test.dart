import 'package:test/test.dart';
import '../lib/skulls.dart';

Carta c(Tipo arriba, Tipo abajo) => Carta(arriba, abajo);
Carta vacia() => Carta(Tipo.Vacio, Tipo.Vacio);

void main() {
  group('Pruebas de Lógica de Puntuación (Skulls of Sedlec)', () {

    
    test('1. Tablero Vacío: Debe sumar 0', () {
      var piramide = [
        [vacia(), vacia()],
        [vacia(), vacia(), vacia()],
        [vacia(), vacia(), vacia(), vacia()]
      ];
      expect(calcularPuntaje(piramide), equals(0));
    });

    test('2. Solo Campesinos: Debe sumar 0 (Sin Reyes no hay puntos)', () {
      var piramide = [
        [c(Tipo.Campesino, Tipo.Campesino), c(Tipo.Campesino, Tipo.Campesino)],
        [vacia(), vacia(), vacia()],
        [vacia(), vacia(), vacia(), vacia()]
      ];
      expect(calcularPuntaje(piramide), equals(0));
    });


    test('3. NIVEL BASE (Pos 1-4) - Rey Abajo (Suelo)', () {
      var piramide = [
        [vacia(), vacia()],
        [vacia(), vacia(), vacia()],
        [c(Tipo.Campesino, Tipo.Rey), vacia(), vacia(), vacia()]
      ];
      expect(calcularPuntaje(piramide), equals(0));
    });

    test('4. NIVEL BASE (Pos 1-4) - Rey Arriba', () {
      var piramide = [
        [vacia(), vacia()],
        [vacia(), vacia(), vacia()],
        [c(Tipo.Rey, Tipo.Campesino), vacia(), vacia(), vacia()]
      ];
      expect(calcularPuntaje(piramide), equals(1));
    });

    test('5. NIVEL MEDIO (Pos 5-7) - Rey Abajo', () {
      var piramide = [
        [vacia(), vacia()],
        [c(Tipo.Campesino, Tipo.Rey), vacia(), vacia()], // Rey aquí
        [c(Tipo.Campesino, Tipo.Campesino), c(Tipo.Campesino, Tipo.Campesino), c(Tipo.Campesino, Tipo.Campesino), c(Tipo.Campesino, Tipo.Campesino)]
      ];
      expect(calcularPuntaje(piramide), equals(8));
    });

    test('6. NIVEL MEDIO (Pos 5-7) - Rey Arriba', () {
      var piramide = [
        [vacia(), vacia()],
        [c(Tipo.Rey, Tipo.Campesino), vacia(), vacia()], 
        [c(Tipo.Campesino, Tipo.Campesino), c(Tipo.Campesino, Tipo.Campesino), vacia(), vacia()]
      ];
      expect(calcularPuntaje(piramide), equals(5));
    });

    test('7. NIVEL CIMA (Pos 8-9) - Rey Arriba (El gran observador)', () {
      var piramide = [
        [c(Tipo.Rey, Tipo.Vacio), vacia()],
        [c(Tipo.Campesino, Tipo.Campesino), vacia(), vacia()],
        [c(Tipo.Campesino, Tipo.Campesino), vacia(), vacia(), vacia()]
      ];
      expect(calcularPuntaje(piramide), equals(4));
    });

    test('8. Cascada Vertical (Torre)', () {
      var piramide = [
        [c(Tipo.Rey, Tipo.Campesino), vacia()],
        [c(Tipo.Rey, Tipo.Campesino), vacia(), vacia()],
        [c(Tipo.Rey, Tipo.Campesino), vacia(), vacia(), vacia()]
      ];
      expect(calcularPuntaje(piramide), equals(9));
    });

    test('9. Tablero Lleno de Reyes (Estrés Máximo)', () {
      var piramide = [
        [c(Tipo.Rey, Tipo.Rey), c(Tipo.Rey, Tipo.Rey)],
        [c(Tipo.Rey, Tipo.Rey), c(Tipo.Rey, Tipo.Rey), c(Tipo.Rey, Tipo.Rey)],
        [c(Tipo.Rey, Tipo.Rey), c(Tipo.Rey, Tipo.Rey), c(Tipo.Rey, Tipo.Rey), c(Tipo.Rey, Tipo.Rey)]
      ];
      expect(calcularPuntaje(piramide), equals(133));
    });
    
    test('10. Huecos intercalados', () {
      var piramide = [
        [c(Tipo.Rey, Tipo.Vacio), vacia()],
        [vacia(), vacia(), vacia()],
        [c(Tipo.Campesino, Tipo.Campesino), c(Tipo.Campesino, Tipo.Campesino), c(Tipo.Campesino, Tipo.Campesino), c(Tipo.Campesino, Tipo.Campesino)]
      ];
      expect(calcularPuntaje(piramide), equals(8));
    });

    group('Lógica de Criminales y Sacerdotes', () {
      test('11. Criminal sin Sacerdotes: 0 pts', () {
        var piramide = [
          [vacia(), vacia()],
          [vacia(), vacia(), vacia()],
          [vacia(), c(Tipo.Criminal, Tipo.Vacio), vacia(), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(0));
      });

      test('12. Criminal y Sacerdote pegados: 2 pts', () {
        var piramide = [
          [vacia(), vacia()],
          [vacia(), vacia(), vacia()],
          [vacia(), c(Tipo.Vacio, Tipo.Criminal), c(Tipo.Vacio, Tipo.Sacerdote), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(2));
      });

      test('13. Criminal con dos sacerdotes adyacentes: solo 2 pts', () {
        var piramide = [
          [vacia(), vacia()],
          [vacia(), vacia(), vacia()],
          [c(Tipo.Vacio, Tipo.Sacerdote), c(Tipo.Vacio, Tipo.Criminal), c(Tipo.Vacio, Tipo.Sacerdote), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(2));
      });

      test('14. Sacerdote ARRIBA detecta Criminal ARRIBA: 2 pts', () {
        var piramide = [
          [vacia(), vacia()],
          [vacia(), vacia(), vacia()],
          [vacia(), c(Tipo.Criminal, Tipo.Vacio), c(Tipo.Sacerdote, Tipo.Vacio), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(2));
      });
    });

    group('ENAMORADOS', () {

      test('15. Enamorado Solitario', () {
        var piramide = [
          [vacia(), vacia()],
          [vacia(), c(Tipo.Enamorado, Tipo.Vacio), vacia()],
          [vacia(), vacia(), vacia(), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(0));
      });

      test('16. Misma Carta: 6 pts', () {
        var piramide = [
          [vacia(), vacia()],
          [vacia(), vacia(), vacia()],
          [c(Tipo.Enamorado, Tipo.Enamorado), vacia(), vacia(), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(6));
      });

      test('17. Vecinos Laterales: 6 pts', () {
        var piramide = [
          [vacia(), vacia()],
          [vacia(), vacia(), vacia()],
          [c(Tipo.Enamorado, Tipo.Vacio), c(Tipo.Enamorado, Tipo.Vacio), vacia(), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(6));
      });

      test('18. Vecinos Verticales: 6 pts', () {
        var piramide = [
          [vacia(), vacia()],
          [c(Tipo.Vacio, Tipo.Enamorado), vacia(), vacia()],
          [c(Tipo.Enamorado, Tipo.Vacio), vacia(), vacia(), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(6));
      });

      test('19. El TRIÁNGULO AMOROSO solo 1 pareja 6 pts', () {
        var piramide = [
          [vacia(), vacia()],
          [vacia(), vacia(), vacia()],
          [c(Tipo.Enamorado, Tipo.Vacio), c(Tipo.Enamorado, Tipo.Vacio), c(Tipo.Enamorado, Tipo.Vacio), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(6));
      });

      test('20. Cuadrado Amoroso 2 Parejas (12 pts)', () {
        var piramide = [
          [c(Tipo.Vacio, Tipo.Enamorado), vacia()],
          [vacia(), c(Tipo.Enamorado, Tipo.Vacio), c(Tipo.Enamorado, Tipo.Enamorado)],
          [vacia(), vacia(), vacia(), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(12));
      });

      test('21. zigzag', () {
        var piramide = [
          [vacia(), vacia()],
          [c(Tipo.Enamorado, Tipo.Vacio),c(Tipo.Vacio,Tipo.Enamorado),c(Tipo.Enamorado, Tipo.Vacio)],
          [vacia(), vacia(), vacia(), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(0));
      });

      test('22. Cadena Larga de Enamorados 2 Parejas 12 pts', () {
        var piramide = [
          [vacia(), vacia()],
          [vacia(), vacia(), vacia()],
          [c(Tipo.Enamorado, Tipo.Vacio), c(Tipo.Enamorado, Tipo.Vacio), c(Tipo.Enamorado, Tipo.Vacio), 
          c(Tipo.Enamorado, Tipo.Vacio)]
        ];
        expect(calcularPuntaje(piramide), equals(12));
      });
      test('23. Ejemplo pizarron', () {
        var piramide = [
          [c(Tipo.Vacio, Tipo.Enamorado), vacia()],
          [vacia(), c(Tipo.Enamorado, Tipo.Vacio), c(Tipo.Enamorado, Tipo.Enamorado)],
          [vacia(), vacia(), vacia(), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(12));
      });
    });

    group('Escenarios Mixtos', () {
      test('24. Criminal puntúa con Sacerdote', () {
        var piramide = [
          [c(Tipo.Rey, Tipo.Vacio), vacia()],
          // Criminal (ve Sacerdote -> +2) | Campesino (Rey lo ve -> +1)
          [c(Tipo.Criminal, Tipo.Sacerdote), c(Tipo.Campesino, Tipo.Vacio), vacia()],
          [vacia(), vacia(), vacia(), vacia()]
        ];
        // Total esperado: 1 (del Rey) + 2 (del Criminal) = 3
        expect(calcularPuntaje(piramide), equals(3));
      }); 

      test('25. Rey, Campesino, Criminal, Sacerdote y Enamorados', () {
        var piramide = [
          [c(Tipo.Rey, Tipo.Enamorado), c(Tipo.Enamorado, Tipo.Vacio)],
          [c(Tipo.Campesino, Tipo.Vacio), vacia(), vacia()],
          [c(Tipo.Criminal, Tipo.Sacerdote), vacia(), vacia(), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(3));
      });
    });

    group('26. CAMPESINOS vs REYES', () {
      test('Campesino sin Reyes: 0 pts', () {
        var piramide = [
          [vacia(), vacia()],
          [vacia(), vacia(), vacia()],
          [c(Tipo.Campesino, Tipo.Vacio), vacia(), vacia(), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(0));
      });

      test('27. Campesino arriba de Rey (fila 0 arriba de Rey en fila1): 2 pts', () {
        var piramide = [
          [c(Tipo.Campesino, Tipo.Vacio), vacia()],
          [vacia(), c(Tipo.Rey, Tipo.Vacio), vacia()],
          [vacia(), vacia(), vacia(), vacia()]
        ];
        // Rey en fila 1 -> minFilaRey = 1, campesino en fila 0 -> f < 1 => +2
        expect(calcularPuntaje(piramide), equals(2));
      });

      test('28. Campesinos en filas 0 y 1 con Rey en fila2: ambos puntúan (4 pts)', () {
        var piramide = [
          [c(Tipo.Campesino, Tipo.Vacio), vacia()],
          [vacia(), c(Tipo.Campesino, Tipo.Vacio), vacia()],
          [vacia(), vacia(), c(Tipo.Rey, Tipo.Vacio), vacia()]
        ];
        // Rey en fila 2 -> campesinos en f=0 and f=1 -> cada uno +2 => 4
        expect(calcularPuntaje(piramide), equals(4));
      });

      test('29. Campesino en misma fila que Rey no puntúa', () {
        var piramide = [
          [vacia(), vacia()],
          [c(Tipo.Campesino, Tipo.Vacio), c(Tipo.Rey, Tipo.Vacio), vacia()],
          [vacia(), vacia(), vacia(), vacia()]
        ];
        // Min fila rey = 1, campesino también en f=1 -> no puntúa
        expect(calcularPuntaje(piramide), equals(0));
      });

      test('30. Múltiples reyes: usar la fila mínima (más alta) entre reyes', () {
        var piramide = [
          [vacia(), c(Tipo.Rey, Tipo.Vacio)], // Rey en fila 0
          [c(Tipo.Campesino, Tipo.Vacio), vacia(), vacia()], // campesino en f=1
          [vacia(), vacia(), c(Tipo.Rey, Tipo.Vacio), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(2));
      });
      group('ASESINOS DE REYES', () {
        test('Rey asesinado por 2 criminales laterales -> carta queda vacía', () {
          var piramide = [
            [vacia(), vacia()],
            [c(Tipo.Criminal, Tipo.Vacio), c(Tipo.Rey, Tipo.Vacio), c(Tipo.Criminal, Tipo.Vacio)],
            [c(Tipo.Campesino, Tipo.Campesino), vacia(), vacia(), vacia()]
          ];
          // Rey en f=1,c=1 (arriba) tiene 2 criminales vecinos en la misma parte (arriba), por lo tanto se voltea.
          expect(calcularPuntaje(piramide), equals(0));
        });

        test('Rey con 1 criminal (no asesinado) suma correctamente', () {
          var piramide = [
            [vacia(), vacia()],
            [c(Tipo.Criminal, Tipo.Vacio), c(Tipo.Rey, Tipo.Vacio), vacia()],
            [c(Tipo.Campesino, Tipo.Vacio), vacia(), vacia(), vacia()]
          ];
          // Rey no asesinado: cuenta 1 campesino en filas inferiores -> 1 punto
          expect(calcularPuntaje(piramide), equals(1));
        });

        test('Rey asesinado por criminales en distintas partes (arriba/abajo) cuenta también', () {
          var piramide = [
            [vacia(), vacia()],
            [c(Tipo.Criminal, Tipo.Vacio), c(Tipo.Rey, Tipo.Vacio), vacia()],
            [vacia(), c(Tipo.Vacio, Tipo.Criminal), vacia(), vacia()]
          ];
          expect(calcularPuntaje(piramide), equals(0));
        });
      });
    });
test('26. Ejemplo pizarron', () {
        var piramide = [
          [c(Tipo.Vacio, Tipo.Enamorado),c(Tipo.Vacio, Tipo.Enamorado)],
          [vacia(), c(Tipo.Enamorado, Tipo.Enamorado), vacia()],
          [vacia(), c(Tipo.Enamorado, Tipo.Vacio), c(Tipo.Enamorado, Tipo.Vacio), vacia()]
        ];
        expect(calcularPuntaje(piramide), equals(18));
      });
       
     test('Test del profe ', () { 
        var piramide = [
          [c(Tipo.Vacio, Tipo.Vacio), c(Tipo.Criminal, Tipo.Campesino)],
          [c(Tipo.Criminal, Tipo.Campesino), c(Tipo.Rey, Tipo.Criminal), c(Tipo.Campesino, Tipo.Vacio)],
          [c(Tipo.Campesino, Tipo.Criminal), c(Tipo.Campesino, Tipo.Vacio), c (Tipo.Rey, Tipo.Vacio), vacia()]
        ];
       expect(calcularPuntaje(piramide), equals(6));
      });
  });
}