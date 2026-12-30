* Damped series LC load with complementary control of output current.
.subckt damped_control vcont1 vdd vout1 vss
Rfeed vdd feed 1k
Lfeed feed vout1 1u
Cout vout1 vss 1p
Rreturn vout1 vss 1k
${prefix}1 vout1 vcont1 vss vss ${nmos} ${width}
${prefix}2 vout1 vcont1 vdd vdd ${pmos} ${mir}
.ends damped_control
