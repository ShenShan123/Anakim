* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2660 vb1 vb2 vb3 vb4 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n17 n14 vss vss ${nmos} ${width}
${prefix}2 n15 n14 vss vss ${nmos} ${width}
${prefix}3 n14 n11 n17 vss ${nmos} ${width}
${prefix}4 vout1 n11 n15 vss ${nmos} ${width}
${prefix}5 n18 vss n10 vss ${nmos} ${width}
${prefix}6 n16 n14 n10 vss ${nmos} ${width}
${prefix}7 n10 vb2 vss vss ${nmos} ${width}
${prefix}8 n14 vb3 n16 vdd ${pmos} ${mir}
${prefix}9 vout1 vb3 n18 vdd ${pmos} ${mir}
${prefix}10 n18 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n16 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n19 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 n19 vss ${nmos} ${width}
${prefix}14 n11 n12 vdd vdd ${pmos} ${mir}
R15 vb4 vss 10k
${prefix}16 n12 n14 vb4 vss ${nmos} ${width}
${prefix}17 n14 vb4 vss vss ${nmos} ${width}
${prefix}18 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}19 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}20 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}21 n13 vclk2 n14 vss ${nmos} ${width}
C22 n14 vout1 1p
C23 n13 vss 1p
.ends sky_at_2660
