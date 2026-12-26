* Adapted from Analog Circuits SKY130. analogtobi_3368, clock. See docs/blocks.md.
.subckt blk_at_3368_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n12 n19 n13 vss ${nmos} ${width}
${prefix}3 n13 n10 vss vss ${nmos} ${width}
${prefix}4 n12 n14 n15 vdd ${pmos} ${mir}
${prefix}5 vout1 n14 n16 vdd ${pmos} ${mir}
${prefix}6 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n10 vss vss ${nmos} ${width}
${prefix}9 vb1 n11 vss vss ${nmos} ${width}
${prefix}10 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 n20 n17 vss ${nmos} ${width}
${prefix}17 n18 n21 n19 vss ${nmos} ${width}
${prefix}18 n18 n20 vss vss ${nmos} ${width}
${prefix}19 n17 n21 vss vss ${nmos} ${width}
C20 n19 vout1 1p
C21 n18 n17 1p
${prefix}22 vss n8 n20 vss ${nmos} ${width}
${prefix}23 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n20 vdd ${pmos} ${mir}
${prefix}26 vss n9 n21 vss ${nmos} ${width}
${prefix}27 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n9 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n9 n21 vdd ${pmos} ${mir}
.ends blk_at_3368_clock
