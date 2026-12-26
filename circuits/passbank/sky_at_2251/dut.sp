* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2251 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n18 n18 vss vss ${nmos} ${width}
${prefix}2 n11 n18 vss vss ${nmos} ${width}
${prefix}3 n16 vref1 n15 vss ${nmos} ${width}
${prefix}4 n14 n17 n15 vss ${nmos} ${width}
${prefix}5 n15 n12 vss vss ${nmos} ${width}
${prefix}6 n18 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}10 n12 n12 vss vss ${nmos} ${width}
${prefix}11 vb1 n13 vss vss ${nmos} ${width}
${prefix}12 n12 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n8 n9 n13 vss ${nmos} ${width}
${prefix}15 n10 n7 n8 vss ${nmos} ${width}
${prefix}16 n9 n9 n8 vss ${nmos} ${width}
${prefix}17 n7 n7 n10 vss ${nmos} ${width}
${prefix}18 n13 n13 vss vss ${nmos} ${width}
${prefix}19 vb2 n10 vss vss ${nmos} ${width}
${prefix}20 n9 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 n7 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n13 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}24 vin1 n11 vout1 vout1 ${nmos} ${width}
R25 n14 vss 10k
R26 n17 vss 10k
R27 vout1 n17 10k
C28 vout1 n14 1p
.ends sky_at_2251
