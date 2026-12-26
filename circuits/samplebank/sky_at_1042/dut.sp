* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_1042 ib1 ib2 ib3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}2 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}3 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}4 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}5 n16 n13 n21 vdd ${pmos} ${mir}
${prefix}6 vout1 n13 n20 vdd ${pmos} ${mir}
${prefix}7 n20 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n18 n10 n15 vdd ${pmos} ${mir}
${prefix}10 n17 vout1 n15 vdd ${pmos} ${mir}
${prefix}11 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}12 ib2 vclk2 ib3 vss ${nmos} ${width}
${prefix}13 ib1 vclk1 ib3 vss ${nmos} ${width}
${prefix}14 n13 n11 vss vss ${nmos} ${width}
${prefix}15 n14 n14 vss vss ${nmos} ${width}
${prefix}16 n12 n11 n19 vss ${nmos} ${width}
${prefix}17 n11 n11 vss vss ${nmos} ${width}
${prefix}18 n18 n11 vss vss ${nmos} ${width}
${prefix}19 n17 n11 vss vss ${nmos} ${width}
${prefix}20 vout1 n14 n18 vss ${nmos} ${width}
${prefix}21 n16 n14 n17 vss ${nmos} ${width}
C22 n10 vss 1p
C23 vout1 vss 1p
R24 n19 vss 10k
D25 ib2 vout1 external_d
.model external_d D is=1e-14 n=1 rs=1
D26 vout1 ib1 external_d
D27 n10 ib2 external_d
D28 ib1 n10 external_d
D29 vin1 ib2 external_d
D30 ib1 vin1 external_d
.ends sky_at_1042
