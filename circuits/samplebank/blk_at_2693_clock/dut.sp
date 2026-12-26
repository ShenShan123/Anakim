* Adapted from Analog Circuits SKY130. analogtobi_2693, clock. See docs/blocks.md.
.subckt blk_at_2693_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n16 n16 vss vss ${nmos} ${width}
${prefix}2 vout1 n16 vss vss ${nmos} ${width}
${prefix}3 n15 vss n14 vss ${nmos} ${width}
${prefix}4 n12 n13 n14 vss ${nmos} ${width}
${prefix}5 n14 n10 vss vss ${nmos} ${width}
${prefix}6 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}9 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n10 n10 vss vss ${nmos} ${width}
${prefix}11 vb1 n11 vss vss ${nmos} ${width}
${prefix}12 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n11 n11 vss vss ${nmos} ${width}
${prefix}15 n9 n11 vss vss ${nmos} ${width}
${prefix}16 n11 n9 vdd vdd ${pmos} ${mir}
R17 vdd n11 10k
R18 vdd n9 10k
${prefix}19 vin1 n17 n12 vss ${nmos} ${width}
${prefix}20 n12 n18 n13 vss ${nmos} ${width}
C21 n13 vout1 1p
C22 n12 vss 1p
${prefix}23 vss n7 n17 vss ${nmos} ${width}
${prefix}24 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n17 vdd ${pmos} ${mir}
${prefix}27 vss n8 n18 vss ${nmos} ${width}
${prefix}28 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n8 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n8 n18 vdd ${pmos} ${mir}
.ends blk_at_2693_clock
