//Iván Mallou López
//Manuel Cordeiro Martinez

#define N 3
#ifndef CAP
#define CAP 10
#endif

short max[N] = {2, 4, 3};   /* Maximo a pedir cada cliente */
short loan[N] = 0;          /* Prestamo actual de cada uno     */
short cash = CAP;           /* Dinero en el banco                  */

#define TOTAL_OK (cash + loan[0] + loan[1] + loan[2] == CAP)

active [N] proctype client()
{
  short request;
  do
  /* Pedir dinero: si no ha llegado a su máximo */
  :: loan[_pid] < max[_pid] ->
       request = 1;
       do
       :: request < max[_pid] - loan[_pid] -> request++
       :: break
       od;
req:   printf("C%d requests %d.   %d:[%d,%d,%d]\n",
              _pid, request, cash, loan[0], loan[1], loan[2]);
       /* Espera hasta que haya efectivo */
       atomic {
         cash >= request ->
         cash = cash - request;
         loan[_pid] = loan[_pid] + request;
         printf("C%d got the money %d.   %d:[%d,%d,%d]\n",
                _pid, request, cash, loan[0], loan[1], loan[2]);
         assert(TOTAL_OK)
       };
       pay: skip

  /* Devolver todo el préstamo sólo si debe algo */
  :: loan[_pid] > 0 ->
       atomic {
         request = loan[_pid];
         cash = cash + request;
         loan[_pid] = 0;
         printf("C%d returns its loan %d.   %d:[%d,%d,%d]\n",
                _pid, request, cash, loan[0], loan[1], loan[2]);
         assert(TOTAL_OK)
       }
  od
}
/* ---- LTL ----- */

/* Safety */
ltl cash_ok  { [] (cash >= 0 && cash <= CAP) }
ltl loans_ok { [] (loan[0] >= 0 && loan[0] <= max[0] &&
                   loan[1] >= 0 && loan[1] <= max[1] &&
                   loan[2] >= 0 && loan[2] <= max[2]) }

ltl live0 { [] (client[0]@req -> <> client[0]@pay) }
ltl live1 { [] (client[1]@req -> <> client[1]@pay) }
ltl live2 { [] (client[2]@req -> <> client[2]@pay) }
