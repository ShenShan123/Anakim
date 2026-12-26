* Adapted from Analog Circuits SKY130. analogtobi_3087, clock. See docs/blocks.md.
.subckt blk_at_3087_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n16 n15 n14 vss ${nmos} ${width}
${prefix}3 n14 vb1 vss vss ${nmos} ${width}
${prefix}4 n16 n12 n11 vdd ${pmos} ${mir}
${prefix}5 vout1 n12 n10 vdd ${pmos} ${mir}
${prefix}6 n10 n16 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n16 vdd vdd ${pmos} ${mir}
${prefix}8 n12 n13 vss vss ${nmos} ${width}
${prefix}9 n12 n12 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
R11 vdd n13 10k
${prefix}12 n13 n13 vss vss ${nmos} ${width}
${prefix}13 vin1 n17 n14 vss ${nmos} ${width}
${prefix}14 n14 n18 n15 vss ${nmos} ${width}
C15 n15 vout1 1p
C16 n14 vss 1p
${prefix}17 vss n8 n17 vss ${nmos} ${width}
${prefix}18 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}19 n8 vclk1 vss vss ${nmos} ${width}
${prefix}20 vdd n8 n17 vdd ${pmos} ${mir}
${prefix}21 vss n9 n18 vss ${nmos} ${width}
${prefix}22 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}23 n9 vclk2 vss vss ${nmos} ${width}
${prefix}24 vdd n9 n18 vdd ${pmos} ${mir}
.ends blk_at_3087_clock
