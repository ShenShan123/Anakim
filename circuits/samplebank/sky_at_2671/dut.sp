* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_2671 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n22 n17 n17 n19 ${pmos} ${mir}
${prefix}2 n23 vss n17 n19 ${pmos} ${mir}
${prefix}3 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}4 n18 vb2 n21 vdd ${pmos} ${mir}
${prefix}5 vout1 vb2 n20 vdd ${pmos} ${mir}
${prefix}6 n21 n18 vdd vdd ${pmos} ${mir}
${prefix}7 n20 n18 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n13 vss vss ${nmos} ${width}
${prefix}9 n22 n13 vss vss ${nmos} ${width}
${prefix}10 n18 n14 n23 vss ${nmos} ${width}
${prefix}11 vout1 n14 n22 vss ${nmos} ${width}
${prefix}12 n14 n14 n13 vss ${nmos} ${width}
${prefix}13 n13 n13 vss vss ${nmos} ${width}
${prefix}14 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n11 vb3 vss ${nmos} ${width}
${prefix}16 n12 n9 n10 vss ${nmos} ${width}
${prefix}17 n11 n11 n10 vss ${nmos} ${width}
${prefix}18 n9 n9 n12 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n15 n12 vss vss ${nmos} ${width}
${prefix}21 n11 n15 vdd vdd ${pmos} ${mir}
${prefix}22 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n15 vdd vdd ${pmos} ${mir}
${prefix}24 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}25 vin1 vclk1 n16 vss ${nmos} ${width}
${prefix}26 n16 vclk2 n17 vss ${nmos} ${width}
C27 n17 vout1 1p
C28 n16 vss 1p
.ends sky_at_2671
