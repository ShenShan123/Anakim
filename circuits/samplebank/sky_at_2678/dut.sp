* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2678 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n13 n13 n15 ${pmos} ${mir}
${prefix}2 n19 vss n13 n15 ${pmos} ${mir}
${prefix}3 n13 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n14 vb3 n17 vdd ${pmos} ${mir}
${prefix}5 vout1 vb3 n16 vdd ${pmos} ${mir}
${prefix}6 n17 n14 vdd vdd ${pmos} ${mir}
${prefix}7 n16 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n19 vb2 vss vss ${nmos} ${width}
${prefix}9 n18 vb2 vss vss ${nmos} ${width}
${prefix}10 n14 n10 n19 vss ${nmos} ${width}
${prefix}11 vout1 n10 n18 vss ${nmos} ${width}
${prefix}12 n20 n10 vss vss ${nmos} ${width}
${prefix}13 n10 n10 n20 vss ${nmos} ${width}
${prefix}14 n10 n11 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n11 n13 vb4 vss ${nmos} ${width}
${prefix}17 n13 vb4 vss vss ${nmos} ${width}
${prefix}18 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}21 n12 vclk2 n13 vss ${nmos} ${width}
C22 n13 vout1 1p
C23 n12 vss 1p
.ends sky_at_2678
