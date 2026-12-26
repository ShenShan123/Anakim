* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3182 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n22 n17 vss vss ${nmos} ${width}
${prefix}2 n18 n17 vss vss ${nmos} ${width}
${prefix}3 n17 n15 n22 vss ${nmos} ${width}
${prefix}4 vout1 n15 n18 vss ${nmos} ${width}
${prefix}5 n23 vss n13 vss ${nmos} ${width}
${prefix}6 n21 n20 n13 vss ${nmos} ${width}
${prefix}7 n13 n14 vss vss ${nmos} ${width}
${prefix}8 n17 vb2 n21 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n23 vdd ${pmos} ${mir}
${prefix}10 n23 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n21 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n15 n15 n14 vss ${nmos} ${width}
${prefix}13 n14 n14 vss vss ${nmos} ${width}
${prefix}14 n15 n16 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n11 vb3 vss ${nmos} ${width}
${prefix}16 n12 n9 n10 vss ${nmos} ${width}
${prefix}17 n11 n11 n10 vss ${nmos} ${width}
${prefix}18 n9 n9 n12 vss ${nmos} ${width}
${prefix}19 vb3 vb3 vss vss ${nmos} ${width}
${prefix}20 n16 n12 vss vss ${nmos} ${width}
${prefix}21 n11 n16 vdd vdd ${pmos} ${mir}
${prefix}22 n9 n16 vdd vdd ${pmos} ${mir}
${prefix}23 vb3 n16 vdd vdd ${pmos} ${mir}
${prefix}24 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}25 vin1 vclk1 n18 vss ${nmos} ${width}
${prefix}26 n19 vclk2 n20 vss ${nmos} ${width}
${prefix}27 n19 vclk1 vss vss ${nmos} ${width}
${prefix}28 n18 vclk2 vss vss ${nmos} ${width}
C29 n20 vout1 1p
C30 n19 n18 1p
.ends sky_at_3182
