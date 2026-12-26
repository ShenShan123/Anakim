* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3175 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}2 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n11 vdd ${pmos} ${mir}
${prefix}4 n9 vb1 n10 vdd ${pmos} ${mir}
${prefix}5 n14 n20 n15 n22 ${pmos} ${mir}
${prefix}6 n17 vss n15 n22 ${pmos} ${mir}
${prefix}7 n15 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n14 vss vss ${nmos} ${width}
${prefix}9 n24 n17 vss vss ${nmos} ${width}
${prefix}10 n25 n14 vss vss ${nmos} ${width}
${prefix}11 n21 n17 vss vss ${nmos} ${width}
${prefix}12 vout1 n12 n23 vss ${nmos} ${width}
${prefix}13 n9 n12 n24 vss ${nmos} ${width}
${prefix}14 n14 n12 n25 vss ${nmos} ${width}
${prefix}15 n17 n12 n21 vss ${nmos} ${width}
${prefix}16 n26 n12 vss vss ${nmos} ${width}
${prefix}17 n12 n12 n26 vss ${nmos} ${width}
${prefix}18 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}19 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}20 vb3 n13 vdd vdd ${pmos} ${mir}
R21 n16 vss 10k
${prefix}22 vb3 vb3 vss vss ${nmos} ${width}
${prefix}23 n13 vb3 n16 vss ${nmos} ${width}
${prefix}24 vin1 vclk1 n18 vss ${nmos} ${width}
${prefix}25 n19 vclk2 n20 vss ${nmos} ${width}
${prefix}26 n19 vclk1 vss vss ${nmos} ${width}
${prefix}27 n18 vclk2 vss vss ${nmos} ${width}
C28 n20 vout1 1p
C29 n19 n18 1p
.ends sky_at_3175
