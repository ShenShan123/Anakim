* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1008 vb1 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 n13 n23 vdd ${pmos} ${mir}
${prefix}2 n11 n11 n24 vdd ${pmos} ${mir}
${prefix}3 n10 n11 n17 vdd ${pmos} ${mir}
${prefix}4 n8 n9 n18 vdd ${pmos} ${mir}
${prefix}5 n9 n9 n25 vdd ${pmos} ${mir}
${prefix}6 vout1 n13 n26 vdd ${pmos} ${mir}
${prefix}7 n16 n13 n19 vdd ${pmos} ${mir}
${prefix}8 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}10 n23 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}13 n26 n7 vdd vdd ${pmos} ${mir}
R14 n15 n14 10k
R15 n16 n13 10k
${prefix}16 n21 n8 vss vss ${nmos} ${width}
${prefix}17 n20 n10 vss vss ${nmos} ${width}
${prefix}18 n10 n10 vss vss ${nmos} ${width}
${prefix}19 n8 n8 vss vss ${nmos} ${width}
${prefix}20 n22 n14 vss vss ${nmos} ${width}
${prefix}21 n13 vb1 vss vss ${nmos} ${width}
${prefix}22 n11 vb1 vss vss ${nmos} ${width}
${prefix}23 n9 vb1 vss vss ${nmos} ${width}
${prefix}24 vout2 n15 n20 vss ${nmos} ${width}
${prefix}25 n14 n15 n22 vss ${nmos} ${width}
${prefix}26 vout1 n15 n21 vss ${nmos} ${width}
${prefix}27 vdd vin2 n24 vss ${nmos} ${width}
${prefix}28 vdd vin1 n25 vss ${nmos} ${width}
${prefix}29 n12 vin2 n18 vss ${nmos} ${width}
${prefix}30 n7 vin1 n17 vss ${nmos} ${width}
.ends sky_at_1008
