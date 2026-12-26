* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2187 vb1 vb2 vb3 vdd vin1 vout1 vref1 vss
${prefix}1 n16 vb1 n24 vdd ${pmos} ${mir}
${prefix}2 n18 vb1 n23 vdd ${pmos} ${mir}
${prefix}3 n12 vb1 n22 vdd ${pmos} ${mir}
${prefix}4 n12 vb1 n21 vdd ${pmos} ${mir}
${prefix}5 n24 n16 vdd vdd ${pmos} ${mir}
${prefix}6 n23 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n22 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n13 n20 vss ${nmos} ${width}
${prefix}10 n12 n13 n19 vss ${nmos} ${width}
${prefix}11 n18 vref1 n17 vss ${nmos} ${width}
${prefix}12 n16 n25 n17 vss ${nmos} ${width}
${prefix}13 n17 vb2 vss vss ${nmos} ${width}
${prefix}14 n20 n12 vss vss ${nmos} ${width}
${prefix}15 n19 n12 vss vss ${nmos} ${width}
${prefix}16 n26 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n26 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n9 n10 vb3 vss ${nmos} ${width}
${prefix}20 n11 n8 n9 vss ${nmos} ${width}
${prefix}21 n10 n10 n9 vss ${nmos} ${width}
${prefix}22 n8 n8 n11 vss ${nmos} ${width}
${prefix}23 vb3 vb3 vss vss ${nmos} ${width}
${prefix}24 n14 n11 vss vss ${nmos} ${width}
${prefix}25 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}26 n8 n14 vdd vdd ${pmos} ${mir}
${prefix}27 vb3 n14 vdd vdd ${pmos} ${mir}
${prefix}28 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}29 vin1 n12 vout1 vout1 ${nmos} ${width}
R30 n15 vss 10k
R31 n25 vss 10k
R32 vout1 n25 10k
C33 vout1 n15 1p
.ends sky_at_2187
