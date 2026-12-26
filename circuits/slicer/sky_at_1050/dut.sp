* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1050 vb1 vb2 vb3 vclk1 vdd vin1 vin2 vin3 vin4 vout1 vout2 vss
${prefix}1 n17 vin3 n19 vdd ${pmos} ${mir}
${prefix}2 n19 vb2 vdd vdd ${pmos} ${mir}
${prefix}3 n16 vclk1 vdd vdd ${pmos} ${mir}
${prefix}4 n12 vclk1 vdd vdd ${pmos} ${mir}
${prefix}5 vout1 vout2 n15 vdd ${pmos} ${mir}
${prefix}6 vout2 vout1 n14 vdd ${pmos} ${mir}
${prefix}7 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n18 vb3 vss vss ${nmos} ${width}
${prefix}10 n17 vin4 n18 vss ${nmos} ${width}
${prefix}11 n16 n17 n13 vss ${nmos} ${width}
${prefix}12 n12 vb1 n13 vss ${nmos} ${width}
${prefix}13 n13 vclk1 vss vss ${nmos} ${width}
${prefix}14 n16 vin1 n13 vss ${nmos} ${width}
${prefix}15 n12 vin2 n13 vss ${nmos} ${width}
${prefix}16 vout2 n12 vss vss ${nmos} ${width}
${prefix}17 vout1 n16 vss vss ${nmos} ${width}
${prefix}18 vout1 vout2 vss vss ${nmos} ${width}
${prefix}19 vout2 vout1 vss vss ${nmos} ${width}
${prefix}20 n15 n16 vss vss ${nmos} ${width}
${prefix}21 n14 n12 vss vss ${nmos} ${width}
C22 n17 vss 1p
.ends sky_at_1050
