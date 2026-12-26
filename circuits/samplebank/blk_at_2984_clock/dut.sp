* Adapted from Analog Circuits SKY130. analogtobi_2984, clock. See docs/blocks.md.
.subckt blk_at_2984_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n17 vss vss ${nmos} ${width}
${prefix}2 n17 n16 vss vss ${nmos} ${width}
${prefix}3 n16 n16 vss vss ${nmos} ${width}
${prefix}4 vout1 n11 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n17 n14 n15 n18 ${pmos} ${mir}
${prefix}7 n16 vss n15 n18 ${pmos} ${mir}
C8 vout1 n17 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n11 n12 vss vss ${nmos} ${width}
${prefix}11 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}13 vb2 n12 vss vss ${nmos} ${width}
${prefix}14 n10 n12 vss vss ${nmos} ${width}
${prefix}15 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}16 n12 vb2 vdd vdd ${pmos} ${mir}
R17 n12 n10 10k
${prefix}18 vin1 n19 n13 vss ${nmos} ${width}
${prefix}19 n13 n20 n14 vss ${nmos} ${width}
C20 n14 vout1 1p
C21 n13 vss 1p
${prefix}22 vss n8 n19 vss ${nmos} ${width}
${prefix}23 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n19 vdd ${pmos} ${mir}
${prefix}26 vss n9 n20 vss ${nmos} ${width}
${prefix}27 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n9 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n9 n20 vdd ${pmos} ${mir}
.ends blk_at_2984_clock
