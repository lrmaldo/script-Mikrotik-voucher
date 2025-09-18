:local username $user
:if ($username = "") do={
    :set username "user_default"
}

:local ahora [/system clock get time]
:local fechaActual [/system clock get date]

:local diaInicio [:pick $fechaActual 8 10]
:local mesNumInicio [:tonum [:pick $fechaActual 5 7]]
:local anioInicio [:pick $fechaActual 0 4]

:local mesesCompletos {"enero";"febrero";"marzo";"abril";"mayo";"junio";"julio";"agosto";"septiembre";"octubre";"noviembre";"diciembre"}
:local mesTextoInicio [:pick $mesesCompletos ($mesNumInicio - 1)]
:local fechaEspanolInicio ($diaInicio . " de " . $mesTextoInicio . " de " . $anioInicio)

:local comentarioActual [/ip hotspot user get [find name=$username] comment]
:if ($comentarioActual = "") do={
    /ip hotspot user set [find name=$username] comment="Inicio: $fechaEspanolInicio $ahora"
}

:log warning "Usuario $username ha iniciado sesión el $fechaEspanolInicio a las $ahora"
