* Adapted from Analog Circuits SKY130. analogtobi_2964, clock. See docs/blocks.md.
.subckt blk_at_2964_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n13 vss vss ${nmos} ${width}
${prefix}2 n11 vss n17 vss ${nmos} ${width}
${prefix}3 n12 n16 n17 vss ${nmos} ${width}
${prefix}4 n17 n13 vss vss ${nmos} ${width}
${prefix}5 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n11 vdd vdd ${pmos} ${mir}
C8 vout1 n11 1p
${prefix}9 vb1 n13 vss vss ${nmos} ${width}
${prefix}10 n13 n13 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n13 n14 vdd vdd ${pmos} ${mir}
${prefix}13 n14 vb2 vss vss ${nmos} ${width}
${prefix}14 n10 vb2 vss vss ${nmos} ${width}
${prefix}15 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n14 vdd vdd ${pmos} ${mir}
R17 vb2 n10 10k
${prefix}18 vin1 n18 n15 vss ${nmos} ${width}
${prefix}19 n15 n19 n16 vss ${nmos} ${width}
C20 n16 vout1 1p
C21 n15 vss 1p
${prefix}22 vss n8 n18 vss ${nmos} ${width}
${prefix}23 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n18 vdd ${pmos} ${mir}
${prefix}26 vss n9 n19 vss ${nmos} ${width}
${prefix}27 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n9 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n9 n19 vdd ${pmos} ${mir}
.ends blk_at_2964_clock
