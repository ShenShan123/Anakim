* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2636 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n13 vb1 n22 vdd ${pmos} ${mir}
${prefix}2 n16 vb1 n21 vdd ${pmos} ${mir}
${prefix}3 n9 vb1 n20 vdd ${pmos} ${mir}
${prefix}4 vout1 vb1 n19 vdd ${pmos} ${mir}
${prefix}5 n22 n13 vdd vdd ${pmos} ${mir}
${prefix}6 n21 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n19 n16 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n10 n18 vss ${nmos} ${width}
${prefix}10 vout1 n10 n17 vss ${nmos} ${width}
${prefix}11 n16 vss n15 vss ${nmos} ${width}
${prefix}12 n13 n13 n15 vss ${nmos} ${width}
${prefix}13 n15 vb2 vss vss ${nmos} ${width}
${prefix}14 n18 n9 vss vss ${nmos} ${width}
${prefix}15 n17 n9 vss vss ${nmos} ${width}
${prefix}16 n23 n10 vss vss ${nmos} ${width}
${prefix}17 n10 n10 n23 vss ${nmos} ${width}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}19 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n11 vdd vdd ${pmos} ${mir}
R21 n14 vss 10k
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n11 vb3 n14 vss ${nmos} ${width}
${prefix}24 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}25 n12 vclk2 n13 vss ${nmos} ${width}
C26 n13 vout1 1p
C27 n12 vss 1p
.ends sky_at_2636
