* Adapted from Analog Circuits SKY130. analogtobi_2126, core. See docs/blocks.md.
.subckt blk_at_2126 vb1 vdd vin1 vin2 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n10 n10 vss vss ${nmos} ${width}
${prefix}3 vout1 vin2 n7 n11 ${pmos} ${mir}
${prefix}4 n10 vin1 n7 n11 ${pmos} ${mir}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 vb1 vb1 vss vss ${nmos} ${width}
${prefix}7 n8 n9 vss vss ${nmos} ${width}
${prefix}8 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
R10 n6 vss 10k
R11 vdd n9 10k
${prefix}12 n9 n9 n6 vss ${nmos} ${width}
.ends blk_at_2126
