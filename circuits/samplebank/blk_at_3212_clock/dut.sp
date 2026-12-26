* Adapted from Analog Circuits SKY130. analogtobi_3212, clock. See docs/blocks.md.
.subckt blk_at_3212_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n17 n17 vss vss ${nmos} ${width}
${prefix}2 vout1 n17 vss vss ${nmos} ${width}
${prefix}3 n13 vss n12 vss ${nmos} ${width}
${prefix}4 n11 n16 n12 vss ${nmos} ${width}
${prefix}5 n12 n9 vss vss ${nmos} ${width}
${prefix}6 n17 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}12 n10 vb1 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n10 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 n18 n14 vss ${nmos} ${width}
${prefix}17 n15 n19 n16 vss ${nmos} ${width}
${prefix}18 n15 n18 vss vss ${nmos} ${width}
${prefix}19 n14 n19 vss vss ${nmos} ${width}
C20 n16 vout1 1p
C21 n15 n14 1p
${prefix}22 vss n7 n18 vss ${nmos} ${width}
${prefix}23 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}26 vss n8 n19 vss ${nmos} ${width}
${prefix}27 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n8 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_3212_clock
