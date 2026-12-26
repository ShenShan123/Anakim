* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1054 ib1 ib2 ib3 ib4 ib5 vclk1 vclk2 vclk3 vdd vin1 vin2 vin3 vin4 vout1 vout2 vss
${prefix}1 n19 n19 vdd vdd ${pmos} ${mir}
${prefix}2 vout2 n23 vdd vdd ${pmos} ${mir}
${prefix}3 n23 n23 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n23 vdd vdd ${pmos} ${mir}
${prefix}5 n22 vclk2 n21 vdd ${pmos} ${mir}
${prefix}6 n16 vclk2 n17 vdd ${pmos} ${mir}
${prefix}7 n25 n21 vdd vdd ${pmos} ${mir}
${prefix}8 n25 n25 vdd vdd ${pmos} ${mir}
${prefix}9 n24 n24 vdd vdd ${pmos} ${mir}
${prefix}10 n24 n17 vdd vdd ${pmos} ${mir}
${prefix}11 vout2 ib4 vss vss ${nmos} ${width}
${prefix}12 vout1 ib3 vss vss ${nmos} ${width}
${prefix}13 n23 ib5 vss vss ${nmos} ${width}
${prefix}14 n19 n19 ib5 vss ${nmos} ${width}
${prefix}15 vin2 vclk3 n20 vss ${nmos} ${width}
${prefix}16 vin4 vclk1 n20 vss ${nmos} ${width}
${prefix}17 vin1 vclk3 n18 vss ${nmos} ${width}
${prefix}18 vin3 vclk1 n18 vss ${nmos} ${width}
${prefix}19 n25 n20 ib1 vss ${nmos} ${width}
${prefix}20 n24 n18 ib1 vss ${nmos} ${width}
${prefix}21 n22 vclk1 n26 vss ${nmos} ${width}
${prefix}22 n21 vclk2 n26 vss ${nmos} ${width}
${prefix}23 n16 vclk1 n26 vss ${nmos} ${width}
${prefix}24 n17 vclk2 n26 vss ${nmos} ${width}
${prefix}25 n25 n21 ib2 vss ${nmos} ${width}
${prefix}26 n24 n17 ib2 vss ${nmos} ${width}
${prefix}27 vdd n24 ib4 vss ${nmos} ${width}
${prefix}28 vdd n25 ib3 vss ${nmos} ${width}
C29 ib4 n22 1p
C30 ib3 n16 1p
.ends sky_at_1054
