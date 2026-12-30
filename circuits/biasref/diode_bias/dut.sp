* Resistor-fed diode-connected pair for a threshold-derived bias.
.subckt diode_bias vdd vout1 vss
Rfeed vdd vout1 40k
${prefix}1 vout1 vout1 vss vss ${nmos} ${width}
${prefix}2 vss vss vout1 vout1 ${pmos} ${mir}
.ends diode_bias
