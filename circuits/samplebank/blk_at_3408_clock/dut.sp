* Adapted from Analog Circuits SKY130. analogtobi_3408, clock. See docs/blocks.md.
.subckt blk_at_3408_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n20 n12 n15 ${pmos} ${mir}
${prefix}2 n13 vss n12 n15 ${pmos} ${mir}
${prefix}3 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 n17 vss ${nmos} ${width}
${prefix}5 n13 n14 n16 vss ${nmos} ${width}
${prefix}6 n17 n13 vss vss ${nmos} ${width}
${prefix}7 n16 n13 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n10 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 n21 n18 vss ${nmos} ${width}
${prefix}17 n19 n22 n20 vss ${nmos} ${width}
${prefix}18 n19 n21 vss vss ${nmos} ${width}
${prefix}19 n18 n22 vss vss ${nmos} ${width}
C20 n20 vout1 1p
C21 n19 n18 1p
${prefix}22 vss n8 n21 vss ${nmos} ${width}
${prefix}23 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n21 vdd ${pmos} ${mir}
${prefix}26 vss n9 n22 vss ${nmos} ${width}
${prefix}27 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n9 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n9 n22 vdd ${pmos} ${mir}
.ends blk_at_3408_clock
