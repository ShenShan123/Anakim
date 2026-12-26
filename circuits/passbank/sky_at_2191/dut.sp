* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2191 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}3 n12 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n15 n23 n16 n19 ${pmos} ${mir}
${prefix}6 n17 vref1 n16 n19 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n20 n15 vss vss ${nmos} ${width}
${prefix}9 n21 n17 vss vss ${nmos} ${width}
${prefix}10 n22 n15 vss vss ${nmos} ${width}
${prefix}11 n18 n17 vss vss ${nmos} ${width}
${prefix}12 n12 n13 n20 vss ${nmos} ${width}
${prefix}13 n9 n13 n21 vss ${nmos} ${width}
${prefix}14 n15 n13 n22 vss ${nmos} ${width}
${prefix}15 n17 n13 n18 vss ${nmos} ${width}
${prefix}16 n24 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n24 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb3 vss vss ${nmos} ${width}
${prefix}20 n8 vb3 vss vss ${nmos} ${width}
${prefix}21 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n14 vdd vdd ${pmos} ${mir}
R23 vb3 n8 10k
${prefix}24 vin1 n12 vout1 vout1 ${nmos} ${width}
R25 n15 vss 10k
R26 n23 vss 10k
R27 vout1 n23 10k
C28 vout1 n15 1p
.ends sky_at_2191
