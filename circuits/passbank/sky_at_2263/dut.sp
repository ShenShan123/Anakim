* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2263 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 n8 n16 vss vss ${nmos} ${width}
${prefix}3 n14 vref1 n13 vss ${nmos} ${width}
${prefix}4 n11 n15 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n17 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n7 vss vss ${nmos} ${width}
${prefix}17 n12 n7 vss vss ${nmos} ${width}
${prefix}18 vb2 n10 n12 vss ${nmos} ${width}
${prefix}19 n10 n10 vss vss ${nmos} ${width}
${prefix}20 n7 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}22 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}23 vin1 n8 vout1 vout1 ${nmos} ${width}
R24 n11 vss 10k
R25 n15 vss 10k
R26 vout1 n15 10k
C27 vout1 n11 1p
.ends sky_at_2263
