* Adapted from Analog Circuits SKY130. analogtobi_2792, clock. See docs/blocks.md.
.subckt blk_at_2792_clock vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n8 n12 n13 vss ${nmos} ${width}
${prefix}3 n13 n9 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vss vss ${nmos} ${width}
${prefix}7 n8 n10 vss vss ${nmos} ${width}
${prefix}8 n9 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
R10 vdd n10 10k
${prefix}11 n14 n10 vss vss ${nmos} ${width}
${prefix}12 n10 n10 vss vss ${nmos} ${width}
${prefix}13 n14 n14 vdd vdd ${pmos} ${mir}
${prefix}14 n10 n14 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 n15 n11 vss ${nmos} ${width}
${prefix}16 n11 n16 n12 vss ${nmos} ${width}
C17 n12 vout1 1p
C18 n11 vss 1p
${prefix}19 vss n6 n15 vss ${nmos} ${width}
${prefix}20 n6 vclk1 vdd vdd ${pmos} ${mir}
${prefix}21 n6 vclk1 vss vss ${nmos} ${width}
${prefix}22 vdd n6 n15 vdd ${pmos} ${mir}
${prefix}23 vss n7 n16 vss ${nmos} ${width}
${prefix}24 n7 vclk2 vdd vdd ${pmos} ${mir}
${prefix}25 n7 vclk2 vss vss ${nmos} ${width}
${prefix}26 vdd n7 n16 vdd ${pmos} ${mir}
.ends blk_at_2792_clock
