* Adapted from Analog Circuits SKY130. analogtobi_2789, clock. See docs/blocks.md.
.subckt blk_at_2789_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n18 vss ${nmos} ${width}
${prefix}2 vb1 n17 n18 vss ${nmos} ${width}
${prefix}3 n18 n14 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n14 vss vss ${nmos} ${width}
${prefix}7 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n12 vb2 vss ${nmos} ${width}
${prefix}9 n13 n10 n11 vss ${nmos} ${width}
${prefix}10 n12 n12 n11 vss ${nmos} ${width}
${prefix}11 n10 n10 n13 vss ${nmos} ${width}
${prefix}12 vb2 vb2 vss vss ${nmos} ${width}
${prefix}13 n15 n13 vss vss ${nmos} ${width}
${prefix}14 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}15 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}16 vb2 n15 vdd vdd ${pmos} ${mir}
${prefix}17 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}18 vin1 n19 n16 vss ${nmos} ${width}
${prefix}19 n16 n20 n17 vss ${nmos} ${width}
C20 n17 vout1 1p
C21 n16 vss 1p
${prefix}22 vss n8 n19 vss ${nmos} ${width}
${prefix}23 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n19 vdd ${pmos} ${mir}
${prefix}26 vss n9 n20 vss ${nmos} ${width}
${prefix}27 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n9 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n9 n20 vdd ${pmos} ${mir}
.ends blk_at_2789_clock
