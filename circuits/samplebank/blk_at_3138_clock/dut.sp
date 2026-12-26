* Adapted from Analog Circuits SKY130. analogtobi_3138, clock. See docs/blocks.md.
.subckt blk_at_3138_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}2 n12 n15 vdd vdd ${pmos} ${mir}
${prefix}3 n16 n12 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}5 n16 n16 vss vss ${nmos} ${width}
${prefix}6 n14 vss n13 vss ${nmos} ${width}
${prefix}7 n12 n12 n13 vss ${nmos} ${width}
${prefix}8 n13 n9 vss vss ${nmos} ${width}
${prefix}9 vout1 n16 vss vss ${nmos} ${width}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 n17 n10 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n9 n17 vdd vdd ${pmos} ${mir}
${prefix}15 n17 n17 vdd vdd ${pmos} ${mir}
R16 vdd n10 10k
${prefix}17 n10 n10 vss vss ${nmos} ${width}
${prefix}18 vin1 n18 n11 vss ${nmos} ${width}
${prefix}19 n11 n19 n12 vss ${nmos} ${width}
C20 n12 vout1 1p
C21 n11 vss 1p
${prefix}22 vss n7 n18 vss ${nmos} ${width}
${prefix}23 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n7 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n7 n18 vdd ${pmos} ${mir}
${prefix}26 vss n8 n19 vss ${nmos} ${width}
${prefix}27 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n8 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n8 n19 vdd ${pmos} ${mir}
.ends blk_at_3138_clock
