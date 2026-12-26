* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2252 vb1 vb2 vdd vin1 vout1 vref1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 n8 n16 vss vss ${nmos} ${width}
${prefix}3 n14 vref1 n13 vss ${nmos} ${width}
${prefix}4 n11 n15 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n10 vss vss ${nmos} ${width}
${prefix}12 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n7 vss vss ${nmos} ${width}
${prefix}15 n12 n7 vss vss ${nmos} ${width}
${prefix}16 vb2 n10 n12 vss ${nmos} ${width}
${prefix}17 n10 n10 vss vss ${nmos} ${width}
${prefix}18 n7 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n10 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 n8 vout1 vout1 ${nmos} ${width}
R22 n11 vss 10k
R23 n15 vss 10k
R24 vout1 n15 10k
C25 vout1 n11 1p
.ends sky_at_2252
