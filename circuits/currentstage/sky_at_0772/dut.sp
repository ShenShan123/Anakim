* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0772 iout2 vb1 vb2 vb3 vdd vin1 vin2 vout1 vss
${prefix}1 iout2 n15 n14 vss ${nmos} ${width}
${prefix}2 n14 vin2 vss vss ${nmos} ${width}
${prefix}3 n16 n26 n9 n20 ${nmos} ${width}
${prefix}4 n22 n17 vss vss ${nmos} ${width}
${prefix}5 n19 n14 n9 n20 ${nmos} ${width}
${prefix}6 n15 vb1 n21 vss ${nmos} ${width}
${prefix}7 n21 n17 vss vss ${nmos} ${width}
${prefix}8 n17 vb1 n22 vss ${nmos} ${width}
${prefix}9 vout1 n12 n13 vss ${nmos} ${width}
${prefix}10 n13 vin1 vss vss ${nmos} ${width}
${prefix}11 n10 vb1 n25 vss ${nmos} ${width}
${prefix}12 n23 n10 vss vss ${nmos} ${width}
${prefix}13 n12 vb1 n23 vss ${nmos} ${width}
${prefix}14 n11 n13 n9 n24 ${nmos} ${width}
${prefix}15 n25 n10 vss vss ${nmos} ${width}
${prefix}16 n18 n26 n9 n24 ${nmos} ${width}
${prefix}17 n15 vb2 n19 vdd ${pmos} ${mir}
${prefix}18 n17 vb2 n16 vdd ${pmos} ${mir}
${prefix}19 n19 vb3 vdd vdd ${pmos} ${mir}
${prefix}20 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}21 n18 vb3 vdd vdd ${pmos} ${mir}
${prefix}22 n12 vb2 n11 vdd ${pmos} ${mir}
${prefix}23 n10 vb2 n18 vdd ${pmos} ${mir}
${prefix}24 n11 vb3 vdd vdd ${pmos} ${mir}
R25 vdd iout2 10k
R26 vdd vout1 10k
.ends sky_at_0772
