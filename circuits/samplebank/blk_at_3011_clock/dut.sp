* Adapted from Analog Circuits SKY130. analogtobi_3011, clock. See docs/blocks.md.
.subckt blk_at_3011_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n17 vss vss ${nmos} ${width}
${prefix}2 n17 n16 vss vss ${nmos} ${width}
${prefix}3 n16 n16 vss vss ${nmos} ${width}
${prefix}4 vout1 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n17 n13 n15 n18 ${pmos} ${mir}
${prefix}7 n16 vss n15 n18 ${pmos} ${mir}
C8 vout1 n17 1p
${prefix}9 n10 n11 vss vss ${nmos} ${width}
${prefix}10 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n14 n9 vss vss ${nmos} ${width}
${prefix}13 vb1 n11 n14 vss ${nmos} ${width}
${prefix}14 n11 n11 vss vss ${nmos} ${width}
${prefix}15 n9 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}17 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 n19 n12 vss ${nmos} ${width}
${prefix}19 n12 n20 n13 vss ${nmos} ${width}
C20 n13 vout1 1p
C21 n12 vss 1p
${prefix}22 vss n7 n19 vss ${nmos} ${width}
${prefix}23 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n19 vdd ${pmos} ${mir}
${prefix}26 vss n8 n20 vss ${nmos} ${width}
${prefix}27 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n8 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n8 n20 vdd ${pmos} ${mir}
.ends blk_at_3011_clock
