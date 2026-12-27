* Analog Circuits SKY130, analogtobi_0811. See docs/source-audit.md.
.subckt gap_at_0811 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n11 vclk1 vss vss ${nmos} ${width}
${prefix}2 n10 vclk2 vss vss ${nmos} ${width}
${prefix}3 n11 vclk2 n12 vss ${nmos} ${width}
${prefix}4 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}5 n14 vclk2 vss vss ${nmos} ${width}
${prefix}6 n13 vclk2 vss vss ${nmos} ${width}
${prefix}7 n14 vclk1 vout1 vss ${nmos} ${width}
${prefix}8 n12 vclk1 n13 vss ${nmos} ${width}
${prefix}9 n16 n12 ib1 vss ${nmos} ${width}
${prefix}10 n17 vss ib1 vss ${nmos} ${width}
${prefix}11 vout1 vb2 n18 vss ${nmos} ${width}
${prefix}12 n19 vb2 n15 vss ${nmos} ${width}
${prefix}13 n18 n19 vss vss ${nmos} ${width}
${prefix}14 n15 n19 vss vss ${nmos} ${width}
C15 n11 n10 1p
C16 n12 vin1 1p
C17 n13 n14 1p
C18 n12 vout1 1p
${prefix}19 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}20 n17 vb3 vdd vdd ${pmos} ${mir}
${prefix}21 vout1 vb1 n16 vdd ${pmos} ${mir}
${prefix}22 n19 vb1 n17 vdd ${pmos} ${mir}
.ends gap_at_0811
