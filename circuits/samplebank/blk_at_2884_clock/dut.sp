* Adapted from Analog Circuits SKY130. analogtobi_2884, clock. See docs/blocks.md.
.subckt blk_at_2884_clock vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 n13 n17 ${pmos} ${mir}
${prefix}2 n15 vss n13 n17 ${pmos} ${mir}
${prefix}3 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n16 n19 vss ${nmos} ${width}
${prefix}5 n15 n16 n18 vss ${nmos} ${width}
${prefix}6 n19 n15 vss vss ${nmos} ${width}
${prefix}7 n18 n15 vss vss ${nmos} ${width}
${prefix}8 vb1 vb1 vss vss ${nmos} ${width}
${prefix}9 n11 n12 vss vss ${nmos} ${width}
${prefix}10 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}11 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}12 vb2 n12 vss vss ${nmos} ${width}
${prefix}13 n10 n12 vss vss ${nmos} ${width}
${prefix}14 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}15 n12 vb2 vdd vdd ${pmos} ${mir}
R16 n12 n10 10k
${prefix}17 vin1 n20 n13 vss ${nmos} ${width}
${prefix}18 n13 n21 n14 vss ${nmos} ${width}
C19 n14 vout1 1p
C20 n13 vss 1p
${prefix}21 vss n8 n20 vss ${nmos} ${width}
${prefix}22 n8 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n8 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n8 n20 vdd ${pmos} ${mir}
${prefix}25 vss n9 n21 vss ${nmos} ${width}
${prefix}26 n9 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n9 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n9 n21 vdd ${pmos} ${mir}
.ends blk_at_2884_clock
