* Adapted from Analog Circuits SKY130. analogtobi_3328, clock. See docs/blocks.md.
.subckt blk_at_3328_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n11 vss ${nmos} ${width}
${prefix}2 n8 n14 n11 vss ${nmos} ${width}
${prefix}3 n11 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n9 vss vss ${nmos} ${width}
${prefix}7 n9 n9 vss vss ${nmos} ${width}
${prefix}8 n16 n10 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n16 vdd vdd ${pmos} ${mir}
${prefix}11 n16 n16 vdd vdd ${pmos} ${mir}
R12 vdd n10 10k
${prefix}13 n15 n10 vss vss ${nmos} ${width}
${prefix}14 n10 n10 vss vss ${nmos} ${width}
${prefix}15 n15 n15 vdd vdd ${pmos} ${mir}
${prefix}16 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n17 n12 vss ${nmos} ${width}
${prefix}18 n13 n18 n14 vss ${nmos} ${width}
${prefix}19 n13 n17 vss vss ${nmos} ${width}
${prefix}20 n12 n18 vss vss ${nmos} ${width}
C21 n14 vout1 1p
C22 n13 n12 1p
${prefix}23 vss n6 n17 vss ${nmos} ${width}
${prefix}24 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}25 n6 vclk1 vss vss ${nmos} ${width}
${prefix}26 vdd n6 n17 vdd ${pmos} ${mir}
${prefix}27 vss n7 n18 vss ${nmos} ${width}
${prefix}28 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}29 n7 vclk2 vss vss ${nmos} ${width}
${prefix}30 vdd n7 n18 vdd ${pmos} ${mir}
.ends blk_at_3328_clock
