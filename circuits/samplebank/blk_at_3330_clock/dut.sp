* Adapted from Analog Circuits SKY130. analogtobi_3330, clock. See docs/blocks.md.
.subckt blk_at_3330_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n9 n15 n12 vss ${nmos} ${width}
${prefix}3 n12 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n10 vss vss ${nmos} ${width}
${prefix}7 n10 n10 vss vss ${nmos} ${width}
${prefix}8 n16 n11 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n11 vss vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 n17 n13 vss ${nmos} ${width}
${prefix}17 n14 n18 n15 vss ${nmos} ${width}
${prefix}18 n14 n17 vss vss ${nmos} ${width}
${prefix}19 n13 n18 vss vss ${nmos} ${width}
C20 n15 vout1 1p
C21 n14 n13 1p
${prefix}22 vss n7 n17 vss ${nmos} ${width}
${prefix}23 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n17 vdd ${pmos} ${mir}
${prefix}26 vss n8 n18 vss ${nmos} ${width}
${prefix}27 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n8 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n8 n18 vdd ${pmos} ${mir}
.ends blk_at_3330_clock
