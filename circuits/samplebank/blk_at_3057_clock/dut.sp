* Adapted from Analog Circuits SKY130. analogtobi_3057, clock. See docs/blocks.md.
.subckt blk_at_3057_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n14 n14 vss vss ${nmos} ${width}
${prefix}3 vout1 n14 n10 n15 ${pmos} ${mir}
${prefix}4 n14 vss n10 n15 ${pmos} ${mir}
${prefix}5 n10 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n12 vss vss ${nmos} ${width}
${prefix}7 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n12 vss vss ${nmos} ${width}
${prefix}9 n9 n12 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n12 vb1 vdd vdd ${pmos} ${mir}
R12 n12 n9 10k
${prefix}13 vin1 n16 n13 vss ${nmos} ${width}
${prefix}14 n13 n17 n14 vss ${nmos} ${width}
C15 n14 vout1 1p
C16 n13 vss 1p
${prefix}17 vss n7 n16 vss ${nmos} ${width}
${prefix}18 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}19 n7 vclk1 vss vss ${nmos} ${width}
${prefix}20 vdd n7 n16 vdd ${pmos} ${mir}
${prefix}21 vss n8 n17 vss ${nmos} ${width}
${prefix}22 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vclk2 vss vss ${nmos} ${width}
${prefix}24 vdd n8 n17 vdd ${pmos} ${mir}
.ends blk_at_3057_clock
