* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2186 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n12 vb1 n21 vdd ${pmos} ${mir}
${prefix}2 n15 vb1 n20 vdd ${pmos} ${mir}
${prefix}3 n8 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n21 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n20 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n9 n17 vss ${nmos} ${width}
${prefix}10 n8 n9 n16 vss ${nmos} ${width}
${prefix}11 n15 vref1 n14 vss ${nmos} ${width}
${prefix}12 n12 n22 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n17 n8 vss vss ${nmos} ${width}
${prefix}15 n16 n8 vss vss ${nmos} ${width}
${prefix}16 n23 n9 vss vss ${nmos} ${width}
${prefix}17 n9 n9 n23 vss ${nmos} ${width}
${prefix}18 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n10 vdd vdd ${pmos} ${mir}
R21 n13 vss 10k
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n10 vb3 n13 vss ${nmos} ${width}
${prefix}24 vin1 n8 vout1 vout1 ${nmos} ${width}
R25 n11 vss 10k
R26 n22 vss 10k
R27 vout1 n22 10k
C28 vout1 n11 1p
.ends sky_at_2186
