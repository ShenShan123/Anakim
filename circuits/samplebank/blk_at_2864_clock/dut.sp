* Adapted from Analog Circuits SKY130. analogtobi_2864, clock. See docs/blocks.md.
.subckt blk_at_2864_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n15 vss ${nmos} ${width}
${prefix}2 n13 n14 n15 vss ${nmos} ${width}
${prefix}3 n15 n11 vss vss ${nmos} ${width}
${prefix}4 n13 n16 n17 vdd ${pmos} ${mir}
${prefix}5 vout1 n16 n18 vdd ${pmos} ${mir}
${prefix}6 n18 n13 vdd vdd ${pmos} ${mir}
${prefix}7 n17 n13 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n11 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n12 vb2 vss vss ${nmos} ${width}
${prefix}13 n10 vb2 vss vss ${nmos} ${width}
${prefix}14 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}15 vb2 n12 vdd vdd ${pmos} ${mir}
R16 vb2 n10 10k
${prefix}17 vin1 n19 n13 vss ${nmos} ${width}
${prefix}18 n13 n20 n14 vss ${nmos} ${width}
C19 n14 vout1 1p
C20 n13 vss 1p
${prefix}21 vss n8 n19 vss ${nmos} ${width}
${prefix}22 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n8 n19 vdd ${pmos} ${mir}
${prefix}25 vss n9 n20 vss ${nmos} ${width}
${prefix}26 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n9 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n9 n20 vdd ${pmos} ${mir}
.ends blk_at_2864_clock
