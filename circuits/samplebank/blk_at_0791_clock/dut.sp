* Adapted from Analog Circuits SKY130. analogtobi_0791, clock. See docs/blocks.md.
.subckt blk_at_0791_clock ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vin2 vin3 vout1 vss
${prefix}1 n16 n25 n18 vss ${nmos} ${width}
${prefix}2 vin3 n24 n14 vss ${nmos} ${width}
${prefix}3 n17 n25 n18 vss ${nmos} ${width}
${prefix}4 vin2 n24 n15 vss ${nmos} ${width}
${prefix}5 n17 n24 vss vss ${nmos} ${width}
${prefix}6 n15 n25 vss vss ${nmos} ${width}
${prefix}7 n16 n24 vss vss ${nmos} ${width}
${prefix}8 n14 n25 vss vss ${nmos} ${width}
${prefix}9 n20 n18 ib1 vss ${nmos} ${width}
${prefix}10 n21 vss ib1 vss ${nmos} ${width}
${prefix}11 vout1 vb2 n22 vss ${nmos} ${width}
${prefix}12 n19 vb2 n23 vss ${nmos} ${width}
${prefix}13 n22 n19 vss vss ${nmos} ${width}
${prefix}14 n23 n19 vss vss ${nmos} ${width}
${prefix}15 n20 vb3 vdd vdd ${pmos} ${mir}
${prefix}16 n21 vb3 vdd vdd ${pmos} ${mir}
${prefix}17 vout1 vb1 n20 vdd ${pmos} ${mir}
${prefix}18 n19 vb1 n21 vdd ${pmos} ${mir}
C19 n18 vout1 1p
C20 n16 n14 1p
C21 n17 n15 1p
C22 n18 vin1 1p
${prefix}23 vss n12 n24 vss ${nmos} ${width}
${prefix}24 n12 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n12 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n12 n24 vdd ${pmos} ${mir}
${prefix}27 vss n13 n25 vss ${nmos} ${width}
${prefix}28 n13 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n13 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n13 n25 vdd ${pmos} ${mir}
.ends blk_at_0791_clock
