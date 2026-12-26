* Adapted from Analog Circuits SKY130. analogtobi_2940, clock. See docs/blocks.md.
.subckt blk_at_2940_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n12 vss vss ${nmos} ${width}
${prefix}2 n10 vss n17 vss ${nmos} ${width}
${prefix}3 n11 n15 n17 vss ${nmos} ${width}
${prefix}4 n17 n12 vss vss ${nmos} ${width}
${prefix}5 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n10 vdd vdd ${pmos} ${mir}
C8 vout1 n10 1p
${prefix}9 n12 n12 vss vss ${nmos} ${width}
${prefix}10 n12 n13 vdd vdd ${pmos} ${mir}
${prefix}11 n13 vb2 vb1 vss ${nmos} ${width}
${prefix}12 vb2 vb1 vss vss ${nmos} ${width}
${prefix}13 vb1 n16 vss vss ${nmos} ${width}
${prefix}14 n16 n16 vss vss ${nmos} ${width}
${prefix}15 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n13 vdd vdd ${pmos} ${mir}
${prefix}17 n16 n13 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 n18 n14 vss ${nmos} ${width}
${prefix}19 n14 n19 n15 vss ${nmos} ${width}
C20 n15 vout1 1p
C21 n14 vss 1p
${prefix}22 vss n8 n18 vss ${nmos} ${width}
${prefix}23 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n18 vdd ${pmos} ${mir}
${prefix}26 vss n9 n19 vss ${nmos} ${width}
${prefix}27 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n9 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n9 n19 vdd ${pmos} ${mir}
.ends blk_at_2940_clock
