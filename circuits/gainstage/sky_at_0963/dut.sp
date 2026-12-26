* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_0963 vb1 vb2 vdd vin1 vin10 vin2 vin3 vin4 vin5 vin6 vin7 vin8 vin9 vout1 vout2 vout3 vout4 vout5 vss
${prefix}1 vout5 n28 n32 vdd ${pmos} ${mir}
${prefix}2 n28 n28 n29 vdd ${pmos} ${mir}
${prefix}3 vout4 n25 n33 vdd ${pmos} ${mir}
${prefix}4 n25 n25 n26 vdd ${pmos} ${mir}
${prefix}5 n32 n29 vdd vdd ${pmos} ${mir}
${prefix}6 n29 n29 vdd vdd ${pmos} ${mir}
${prefix}7 n33 n26 vdd vdd ${pmos} ${mir}
${prefix}8 n26 n26 vdd vdd ${pmos} ${mir}
${prefix}9 vout3 n22 vdd vdd ${pmos} ${mir}
${prefix}10 n22 n22 vdd vdd ${pmos} ${mir}
${prefix}11 vout2 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n34 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}14 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}15 n30 vin10 n27 vss ${nmos} ${width}
${prefix}16 n31 vin9 n27 vss ${nmos} ${width}
${prefix}17 vout4 vin8 n24 vss ${nmos} ${width}
${prefix}18 n25 vin7 n24 vss ${nmos} ${width}
${prefix}19 vout3 vin6 n23 vss ${nmos} ${width}
${prefix}20 n22 vin5 n23 vss ${nmos} ${width}
${prefix}21 vout2 vin4 n21 vss ${nmos} ${width}
${prefix}22 n34 vin3 n21 vss ${nmos} ${width}
${prefix}23 vout1 vin2 n20 vss ${nmos} ${width}
${prefix}24 n19 vin1 n20 vss ${nmos} ${width}
${prefix}25 vout5 vb2 n30 vss ${nmos} ${width}
${prefix}26 n28 vb2 n31 vss ${nmos} ${width}
R27 n27 vss 10k
R28 n24 vss 10k
R29 n23 vss 10k
R30 n21 vss 10k
R31 n20 vss 10k
.ends sky_at_0963
