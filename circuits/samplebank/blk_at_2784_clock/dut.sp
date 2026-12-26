* Adapted from Analog Circuits SKY130. analogtobi_2784, clock. See docs/blocks.md.
.subckt blk_at_2784_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n15 vss ${nmos} ${width}
${prefix}2 vb1 n14 n15 vss ${nmos} ${width}
${prefix}3 n15 n11 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vss vss ${nmos} ${width}
${prefix}7 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n12 vb2 vss vss ${nmos} ${width}
${prefix}9 n10 vb2 vss vss ${nmos} ${width}
${prefix}10 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}11 vb2 n12 vdd vdd ${pmos} ${mir}
R12 vb2 n10 10k
${prefix}13 vin1 n16 n13 vss ${nmos} ${width}
${prefix}14 n13 n17 n14 vss ${nmos} ${width}
C15 n14 vout1 1p
C16 n13 vss 1p
${prefix}17 vss n8 n16 vss ${nmos} ${width}
${prefix}18 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}19 n8 vclk1 vss vss ${nmos} ${width}
${prefix}20 vdd n8 n16 vdd ${pmos} ${mir}
${prefix}21 vss n9 n17 vss ${nmos} ${width}
${prefix}22 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}23 n9 vclk2 vss vss ${nmos} ${width}
${prefix}24 vdd n9 n17 vdd ${pmos} ${mir}
.ends blk_at_2784_clock
