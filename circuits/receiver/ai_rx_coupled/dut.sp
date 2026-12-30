* Adapted from AICircuit. See docs/source-audit.md.
* AC couple the mixer into a midrail-biased cascode input pair.
.subckt ai_rx_coupled ip im a b op om vdd vss
${prefix}ln5 lnet4 lnet4 vss vss ${nmos} ${width} M=8
${prefix}ln4 lnet12 vdd lnet10 vss ${nmos} ${mir} M=8
${prefix}ln3 lnet10 lnet9 lnet11 vss ${nmos} ${width} M=8
${prefix}ln0 lnet6 lnet3 lnet5 vss ${nmos} ${width} M=8
${prefix}ln2 lnet1 lnet1 vss vss ${nmos} ${width} M=8
${prefix}ln1 lnet7 vdd lnet6 vss ${nmos} ${mir} M=8
Rl5 vdd lnet12 2k
Rl4 vdd lnet4 '3k/vb'
Rl3 lnet4 lnet8 10k
Rl2 vdd lnet7 2k
Rl1 lnet1 lnet2 10k
Rl0 vdd lnet1 '3k/vb'
RLl5 vdd wLl5 1
Ll5 wLl5 lnet12 10n
RLl4 lnet8 wLl4 1
Ll4 wLl4 lnet9 5n
RLl3 lnet11 wLl3 1
Ll3 wLl3 vss 1n
RLl2 lnet5 wLl2 1
Ll2 wLl2 vss 1n
RLl1 lnet2 wLl1 1
Ll1 wLl1 lnet3 5n
RLl0 vdd wLl0 1
Ll0 wLl0 lnet7 10n
Cl5 lnet12 lm 10p
Cl4 lm vss 100f
Cl3 im lnet8 10p
Cl2 lp vss 100f
Cl1 lnet7 lp 10p
Cl0 ip lnet2 10p
${prefix}mn5 mnet2 rm mnet3 vss ${nmos} ${width} M=4
${prefix}mn4 mnet1 rp mnet3 vss ${nmos} ${width} M=4
${prefix}mn3 fm a mnet2 vss ${nmos} ${mir} M=4
${prefix}mn2 fp b mnet2 vss ${nmos} ${mir} M=4
${prefix}mn1 fm b mnet1 vss ${nmos} ${mir} M=4
${prefix}mn0 fp a mnet1 vss ${nmos} ${mir} M=4
Rm1 vdd fm 5k
Rm0 vdd fp 5k
Cm1 vdd fm 100f
Cm0 vdd fp 100f
Gmi14 mnet3 vss cur='vb*100u'
Rdcp lp vss 1g
Cmixp lp rp 10p
Rmixp rp cm 10k
Rfp fp xp 1k
Cfp xp vss 100f
Rdcm lm vss 1g
Cmixm lm rm 10p
Rmixm rm cm 10k
Rfm fm xm 1k
Cfm xm vss 100f
Vcm cm vss '0.5*vd'
Vcas cas vss '0.8*vd'
${prefix}cn3 cnet2 gm cnet4 vss ${nmos} ${width} M=4
${prefix}cn2 om cas cnet2 vss ${nmos} ${mir} M=4
${prefix}cn1 cnet1 gp cnet4 vss ${nmos} ${width} M=4
${prefix}cn0 op cas cnet1 vss ${nmos} ${mir} M=4
Rc1 vdd om 5k
Rc0 vdd op 5k
Cc1 om vss 100f
Cc0 op vss 100f
Gci10 cnet4 vss cur='vb*100u'
Cifp xp gp 10p
Cifm xm gm 10p
Rifp gp cm 100k
Rifm gm cm 100k
.ends ai_rx_coupled
