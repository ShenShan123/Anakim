* Adapted from Analog Circuits SKY130. analogtobi_2712, clock. See docs/blocks.md.
.subckt blk_at_2712_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n14 vss n13 vss ${nmos} ${width}
${prefix}4 n11 n12 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n16 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n17 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
R16 n10 n15 10k
R17 vdd n15 10k
R18 vdd n10 10k
${prefix}19 n15 n10 vss vss ${nmos} ${width}
${prefix}20 n10 n10 vss vss ${nmos} ${width}
${prefix}21 vin1 n18 n11 vss ${nmos} ${width}
${prefix}22 n11 n19 n12 vss ${nmos} ${width}
C23 n12 vout1 1p
C24 n11 vss 1p
${prefix}25 vss n7 n18 vss ${nmos} ${width}
${prefix}26 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}27 n7 vclk1 vss vss ${nmos} ${width}
${prefix}28 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}29 vss n8 n19 vss ${nmos} ${width}
${prefix}30 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}31 n8 vclk2 vss vss ${nmos} ${width}
${prefix}32 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_2712_clock
