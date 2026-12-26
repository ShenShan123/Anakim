* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.
.subckt sky_at_3171 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}2 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 vb1 n12 vdd ${pmos} ${mir}
${prefix}4 n10 vb1 n11 vdd ${pmos} ${mir}
${prefix}5 n15 n20 n16 n22 ${pmos} ${mir}
${prefix}6 n17 vss n16 n22 ${pmos} ${mir}
${prefix}7 n16 vb2 vdd vdd ${pmos} ${mir}
${prefix}8 n23 n15 vss vss ${nmos} ${width}
${prefix}9 n24 n17 vss vss ${nmos} ${width}
${prefix}10 n25 n15 vss vss ${nmos} ${width}
${prefix}11 n21 n17 vss vss ${nmos} ${width}
${prefix}12 vout1 n13 n23 vss ${nmos} ${width}
${prefix}13 n10 n13 n24 vss ${nmos} ${width}
${prefix}14 n15 n13 n25 vss ${nmos} ${width}
${prefix}15 n17 n13 n21 vss ${nmos} ${width}
${prefix}16 n26 n13 vss vss ${nmos} ${width}
${prefix}17 n13 n13 n26 vss ${nmos} ${width}
${prefix}18 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}19 n14 vb3 vss vss ${nmos} ${width}
${prefix}20 n9 vb3 vss vss ${nmos} ${width}
${prefix}21 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}22 vb3 n14 vdd vdd ${pmos} ${mir}
R23 vb3 n9 10k
${prefix}24 vin1 vclk1 n18 vss ${nmos} ${width}
${prefix}25 n19 vclk2 n20 vss ${nmos} ${width}
${prefix}26 n19 vclk1 vss vss ${nmos} ${width}
${prefix}27 n18 vclk2 vss vss ${nmos} ${width}
C28 n20 vout1 1p
C29 n19 n18 1p
.ends sky_at_3171
