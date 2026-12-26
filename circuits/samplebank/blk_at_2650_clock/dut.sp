* Adapted from Analog Circuits SKY130. analogtobi_2650, clock. See docs/blocks.md.
.subckt blk_at_2650_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n18 n15 vss vss ${nmos} ${width}
${prefix}2 n16 n15 vss vss ${nmos} ${width}
${prefix}3 n15 n12 n18 vss ${nmos} ${width}
${prefix}4 vout1 n12 n16 vss ${nmos} ${width}
${prefix}5 n19 vss n10 vss ${nmos} ${width}
${prefix}6 n17 n15 n10 vss ${nmos} ${width}
${prefix}7 n10 n11 vss vss ${nmos} ${width}
${prefix}8 n15 vb2 n17 vdd ${pmos} ${mir}
${prefix}9 vout1 vb2 n19 vdd ${pmos} ${mir}
${prefix}10 n19 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n17 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n12 n12 n11 vss ${nmos} ${width}
${prefix}13 n11 n11 vss vss ${nmos} ${width}
${prefix}14 n12 n13 vdd vdd ${pmos} ${mir}
R15 vdd n20 10k
R16 n13 vss 10k
${prefix}17 n13 n13 n20 vdd ${pmos} ${mir}
${prefix}18 vin1 n21 n14 vss ${nmos} ${width}
${prefix}19 n14 n22 n15 vss ${nmos} ${width}
C20 n15 vout1 1p
C21 n14 vss 1p
${prefix}22 vss n8 n21 vss ${nmos} ${width}
${prefix}23 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}24 n8 vclk1 vss vss ${nmos} ${width}
${prefix}25 vdd n8 n21 vdd ${pmos} ${mir}
${prefix}26 vss n9 n22 vss ${nmos} ${width}
${prefix}27 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}28 n9 vclk2 vss vss ${nmos} ${width}
${prefix}29 vdd n9 n22 vdd ${pmos} ${mir}
.ends blk_at_2650_clock
