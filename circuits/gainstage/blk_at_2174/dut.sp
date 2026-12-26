* Adapted from Analog Circuits SKY130. analogtobi_2174, core. See docs/blocks.md.
.subckt blk_at_2174 vb1 vb2 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 vin1 n11 vss ${nmos} ${width}
${prefix}2 n12 vin2 n11 vss ${nmos} ${width}
${prefix}3 n11 vb1 vss vss ${nmos} ${width}
${prefix}4 n12 n9 n8 vdd ${pmos} ${mir}
${prefix}5 vout1 n9 n7 vdd ${pmos} ${mir}
${prefix}6 n7 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n8 n12 vdd vdd ${pmos} ${mir}
${prefix}8 n9 n10 vss vss ${nmos} ${width}
${prefix}9 n9 n9 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
R11 n10 n13 10k
R12 vdd n13 10k
R13 vdd n10 10k
${prefix}14 n13 n10 vss vss ${nmos} ${width}
${prefix}15 n10 n10 vss vss ${nmos} ${width}
.ends blk_at_2174
