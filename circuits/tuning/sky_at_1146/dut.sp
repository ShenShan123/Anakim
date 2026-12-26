* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1146 ib1 vcont1 vcont2 vcont3 vcont4 vcont5 vcont6 vdd vout1 vout2 vss
${prefix}1 vout2 vout1 n12 vdd ${pmos} ${mir}
${prefix}2 vout1 vout2 n12 vdd ${pmos} ${mir}
${prefix}3 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}4 n12 n11 vdd vdd ${pmos} ${mir}
L5 vout1 vout2 1u
${prefix}6 ib1 ib1 vss vss ${nmos} ${width}
${prefix}7 n11 ib1 vss vss ${nmos} ${width}
${prefix}8 vout2 vout1 vss vss ${nmos} ${width}
${prefix}9 vout1 vout2 vss vss ${nmos} ${width}
${prefix}10 vcont6 vout1 vcont6 vss ${nmos} ${width}
${prefix}11 vcont6 vout2 vcont6 vss ${nmos} ${width}
${prefix}12 vcont5 vout2 vcont5 vss ${nmos} ${width}
${prefix}13 vcont5 vout1 vcont5 vss ${nmos} ${width}
${prefix}14 vcont4 vout1 vcont4 vss ${nmos} ${width}
${prefix}15 vcont4 vout2 vcont4 vss ${nmos} ${width}
${prefix}16 vcont3 vout2 vcont3 vss ${nmos} ${width}
${prefix}17 vcont3 vout1 vcont3 vss ${nmos} ${width}
${prefix}18 vout2 vcont2 vout2 vss ${nmos} ${width}
${prefix}19 vout1 vcont2 vout1 vss ${nmos} ${width}
${prefix}20 vcont1 vout2 vcont1 vss ${nmos} ${width}
${prefix}21 vcont1 vout1 vcont1 vss ${nmos} ${width}
.ends sky_at_1146
