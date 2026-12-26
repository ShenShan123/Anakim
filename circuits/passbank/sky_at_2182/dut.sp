* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2182 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n13 vb1 n21 vdd ${pmos} ${mir}
${prefix}2 n15 vb1 n20 vdd ${pmos} ${mir}
${prefix}3 n9 vb1 n19 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n18 vdd ${pmos} ${mir}
${prefix}5 n21 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n20 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n19 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n18 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 n17 vss ${nmos} ${width}
${prefix}10 n9 n10 n16 vss ${nmos} ${width}
${prefix}11 n15 vref1 n14 vss ${nmos} ${width}
${prefix}12 n13 n22 n14 vss ${nmos} ${width}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n17 n9 vss vss ${nmos} ${width}
${prefix}15 n16 n9 vss vss ${nmos} ${width}
${prefix}16 n23 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n23 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n11 vb3 vss vss ${nmos} ${width}
${prefix}20 n8 vb3 vss vss ${nmos} ${width}
${prefix}21 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n11 vdd vdd ${pmos} ${mir}
R23 vb3 n8 10k
${prefix}24 vin1 n9 vout1 vout1 ${nmos} ${width}
R25 n12 vss 10k
R26 n22 vss 10k
R27 vout1 n22 10k
C28 vout1 n12 1p
.ends sky_at_2182
