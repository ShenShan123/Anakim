* Adapted from Analog Circuits SKY130. analogtobi_3072, clock. See docs/blocks.md.
.subckt blk_at_3072_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n15 vss vss ${nmos} ${width}
${prefix}2 n15 n15 vss vss ${nmos} ${width}
${prefix}3 vout1 n15 n11 n16 ${pmos} ${mir}
${prefix}4 n15 vss n11 n16 ${pmos} ${mir}
${prefix}5 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n12 vb1 vss vss ${nmos} ${width}
${prefix}7 vb1 vb1 vss vss ${nmos} ${width}
${prefix}8 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}9 vb1 n13 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 n17 n10 vss vss ${nmos} ${width}
${prefix}12 n13 vb2 n17 vss ${nmos} ${width}
${prefix}13 vb2 vb2 vss vss ${nmos} ${width}
${prefix}14 n10 n13 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n18 n14 vss ${nmos} ${width}
${prefix}18 n14 n19 n15 vss ${nmos} ${width}
C19 n15 vout1 1p
C20 n14 vss 1p
${prefix}21 vss n8 n18 vss ${nmos} ${width}
${prefix}22 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n8 n18 vdd ${pmos} ${mir}
${prefix}25 vss n9 n19 vss ${nmos} ${width}
${prefix}26 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n9 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n9 n19 vdd ${pmos} ${mir}
.ends blk_at_3072_clock
