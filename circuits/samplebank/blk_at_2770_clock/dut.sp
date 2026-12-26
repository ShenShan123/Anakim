* Adapted from Analog Circuits SKY130. analogtobi_2770, clock. See docs/blocks.md.
.subckt blk_at_2770_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n16 vdd vdd ${pmos} ${mir}
${prefix}2 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}3 n18 n13 n14 n17 ${pmos} ${mir}
${prefix}4 n15 vss n14 n17 ${pmos} ${mir}
${prefix}5 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}6 vout1 n18 vss vss ${nmos} ${width}
${prefix}7 n16 n15 vss vss ${nmos} ${width}
${prefix}8 n18 n18 vss vss ${nmos} ${width}
${prefix}9 n15 n15 vss vss ${nmos} ${width}
${prefix}10 n10 vb1 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vss vss ${nmos} ${width}
${prefix}12 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}14 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n11 vdd vdd ${pmos} ${mir}
R16 n15 vss 10k
${prefix}17 vb2 vb2 vss vss ${nmos} ${width}
${prefix}18 n11 vb2 n15 vss ${nmos} ${width}
${prefix}19 vin1 n19 n12 vss ${nmos} ${width}
${prefix}20 n12 n20 n13 vss ${nmos} ${width}
C21 n13 vout1 1p
C22 n12 vss 1p
${prefix}23 vss n8 n19 vss ${nmos} ${width}
${prefix}24 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n8 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n8 n19 vdd ${pmos} ${mir}
${prefix}27 vss n9 n20 vss ${nmos} ${width}
${prefix}28 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n9 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n9 n20 vdd ${pmos} ${mir}
.ends blk_at_2770_clock
