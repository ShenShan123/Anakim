* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2260 vb1 vb2 vdd vin1 vout1 vref1 vss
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
R16 n9 vss 10k
${prefix}17 vb2 n11 n9 vss ${nmos} ${width}
${prefix}18 n11 n9 vss vss ${nmos} ${width}
${prefix}19 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}20 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}21 vin1 n7 vout1 vout1 ${nmos} ${width}
R22 n10 vss 10k
R23 n14 vss 10k
R24 vout1 n14 10k
C25 vout1 n10 1p
.ends sky_at_2260
