* Adapted from Analog Circuits SKY130. analogtobi_2687, clock. See docs/blocks.md.
.subckt blk_at_2687_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n15 n15 vss vss ${nmos} ${width}
${prefix}2 vout1 n15 vss vss ${nmos} ${width}
${prefix}3 n14 vss n13 vss ${nmos} ${width}
${prefix}4 n11 n12 n13 vss ${nmos} ${width}
${prefix}5 n13 n9 vss vss ${nmos} ${width}
${prefix}6 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n14 vdd vdd ${pmos} ${mir}
${prefix}8 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}9 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vss vss ${nmos} ${width}
${prefix}11 n9 n10 vdd vdd ${pmos} ${mir}
R12 vb1 vss 10k
${prefix}13 n10 n12 vb1 vss ${nmos} ${width}
${prefix}14 n12 vb1 vss vss ${nmos} ${width}
${prefix}15 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}17 vin1 n16 n11 vss ${nmos} ${width}
${prefix}18 n11 n17 n12 vss ${nmos} ${width}
C19 n12 vout1 1p
C20 n11 vss 1p
${prefix}21 vss n7 n16 vss ${nmos} ${width}
${prefix}22 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}23 n7 vclk1 vss vss ${nmos} ${width}
${prefix}24 vdd n7 n16 vdd ${pmos} ${mir}
${prefix}25 vss n8 n17 vss ${nmos} ${width}
${prefix}26 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}27 n8 vclk2 vss vss ${nmos} ${width}
${prefix}28 vdd n8 n17 vdd ${pmos} ${mir}
.ends blk_at_2687_clock
