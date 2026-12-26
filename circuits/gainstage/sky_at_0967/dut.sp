* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0967 vb1 vb2 vb3 vb4 vdd vin1 vin2 vin3 vin4 vin5 vin6 vout1 vout2 vout3 vout4 vout5 vout6 vss
${prefix}1 vout6 vb2 n18 vdd ${pmos} ${mir}
${prefix}2 vout3 vb2 n23 vdd ${pmos} ${mir}
${prefix}3 vout4 vb2 n21 vdd ${pmos} ${mir}
${prefix}4 vout2 vb2 n24 vdd ${pmos} ${mir}
${prefix}5 n18 vin3 vdd vdd ${pmos} ${mir}
${prefix}6 n21 vin2 vdd vdd ${pmos} ${mir}
${prefix}7 n24 vin1 vdd vdd ${pmos} ${mir}
${prefix}8 vout5 vb1 vdd vdd ${pmos} ${mir}
${prefix}9 vss vb1 vdd vdd ${pmos} ${mir}
${prefix}10 n23 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n18 vb4 vss vss ${nmos} ${width}
${prefix}13 vout6 vb4 vss vss ${nmos} ${width}
${prefix}14 n20 vb4 vss vss ${nmos} ${width}
${prefix}15 vout2 vb4 vss vss ${nmos} ${width}
${prefix}16 n19 vin6 vss vss ${nmos} ${width}
${prefix}17 n22 vin5 vss vss ${nmos} ${width}
${prefix}18 n25 vin4 vss vss ${nmos} ${width}
${prefix}19 vout5 vb3 n19 vss ${nmos} ${width}
${prefix}20 vout4 vb3 n20 vss ${nmos} ${width}
${prefix}21 vout3 vb3 n22 vss ${nmos} ${width}
${prefix}22 vout1 vb3 n25 vss ${nmos} ${width}
.ends sky_at_0967
