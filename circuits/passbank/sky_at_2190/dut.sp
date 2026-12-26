* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2190 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}2 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}3 n11 vb1 n10 vdd ${pmos} ${mir}
${prefix}4 n8 vb1 n9 vdd ${pmos} ${mir}
${prefix}5 n14 n22 n15 n18 ${pmos} ${mir}
${prefix}6 n16 vref1 n15 n18 ${pmos} ${mir}
${prefix}7 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n14 vss vss ${nmos} ${width}
${prefix}9 n20 n16 vss vss ${nmos} ${width}
${prefix}10 n21 n14 vss vss ${nmos} ${width}
${prefix}11 n17 n16 vss vss ${nmos} ${width}
${prefix}12 n11 n12 n19 vss ${nmos} ${width}
${prefix}13 n8 n12 n20 vss ${nmos} ${width}
${prefix}14 n14 n12 n21 vss ${nmos} ${width}
${prefix}15 n16 n12 n17 vss ${nmos} ${width}
${prefix}16 n23 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n23 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n13 vb3 vss vss ${nmos} ${width}
${prefix}20 vb3 vb3 vss vss ${nmos} ${width}
${prefix}21 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n13 vdd vdd ${pmos} ${mir}
${prefix}23 vin1 n11 vout1 vout1 ${nmos} ${width}
R24 n14 vss 10k
R25 n22 vss 10k
R26 vout1 n22 10k
C27 vout1 n14 1p
.ends sky_at_2190
