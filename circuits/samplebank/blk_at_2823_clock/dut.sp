* Adapted from Analog Circuits SKY130. analogtobi_2823, clock. See docs/blocks.md.
.subckt blk_at_2823_clock vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n14 vss ${nmos} ${width}
${prefix}2 n9 n13 n14 vss ${nmos} ${width}
${prefix}3 n14 n10 vss vss ${nmos} ${width}
${prefix}4 vout1 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vss vss ${nmos} ${width}
${prefix}7 n9 n15 vss vss ${nmos} ${width}
${prefix}8 n15 n15 vss vss ${nmos} ${width}
${prefix}9 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n11 vdd vdd ${pmos} ${mir}
${prefix}12 n11 vb1 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vss vss ${nmos} ${width}
${prefix}14 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}15 vb1 n11 vdd vdd ${pmos} ${mir}
${prefix}16 vin1 n16 n12 vss ${nmos} ${width}
${prefix}17 n12 n17 n13 vss ${nmos} ${width}
C18 n13 vout1 1p
C19 n12 vss 1p
${prefix}20 vss n7 n16 vss ${nmos} ${width}
${prefix}21 n7 vclk1 vdd vdd ${pmos} ${mir}
${prefix}22 n7 vclk1 vss vss ${nmos} ${width}
${prefix}23 vdd n7 n16 vdd ${pmos} ${mir}
${prefix}24 vss n8 n17 vss ${nmos} ${width}
${prefix}25 n8 vclk2 vdd vdd ${pmos} ${mir}
${prefix}26 n8 vclk2 vss vss ${nmos} ${width}
${prefix}27 vdd n8 n17 vdd ${pmos} ${mir}
.ends blk_at_2823_clock
