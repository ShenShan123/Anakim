* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2261 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 n7 n15 vss vss ${nmos} ${width}
${prefix}3 n13 vref1 n12 vss ${nmos} ${width}
${prefix}4 n10 n14 n12 vss ${nmos} ${width}
${prefix}5 n12 n8 vss vss ${nmos} ${width}
${prefix}6 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n7 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n8 vss vss ${nmos} ${width}
${prefix}11 n8 n8 vss vss ${nmos} ${width}
${prefix}12 n16 n9 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}17 n9 vb2 vdd vdd ${pmos} ${mir}
R18 n11 vss 10k
${prefix}19 n9 n9 vss vss ${nmos} ${width}
${prefix}20 vb2 n9 n11 vss ${nmos} ${width}
${prefix}21 vin1 n7 vout1 vout1 ${nmos} ${width}
R22 n10 vss 10k
R23 n14 vss 10k
R24 vout1 n14 10k
C25 vout1 n10 1p
.ends sky_at_2261
