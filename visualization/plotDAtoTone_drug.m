%%
% October 2026
% 
% Cohort 3C: PFC DA + DMS DA
% Analysis: tone-evoked and lick-evoked DA signal

%% VARIABLES
% b = 1; % signal G0
% b = 2; % signal G1
b = menu('Select signal:',comb(1).FPnames);

injWin = [0 14; 15 30; 45 60]; injWin = injWin*60; % injection window, in seconds

%% PLOT

fig = figure; theme(fig, 'light');
tiledlayout(size(injWin,1), length(comb));
sp = gobjects(size(injWin,1), length(comb));
clr = {'g','b','r','m'};
lbl = {'hit','miss','FA','CR'};

for a = 1:length(comb)
    beh = comb(a).beh;
    fp  = comb(a).FP{b}; fpLbl = comb(a).FPnames{b};
    Fs  = comb(a).Fs;

    toneGoHit  = beh.hit.tone - 0.75;
    toneGoMiss = beh.miss.tone - 0.75;
    toneNoFA   = beh.falseAlarm.tone - 0.75;
    toneNoCR   = beh.corrReject.tone - 0.75;
    ev = {toneGoHit, toneGoMiss, toneNoFA, toneNoCR};
    xlbl = 'tone';

    % endGoHit  = beh.hit.end - 0.75;
    % endGoMiss = [];
    % endNoFA   = beh.falseAlarm.end - 0.75;
    % endNoCR   = [];
    % ev = {endGoHit, endGoMiss, endNoFA, endNoCR};
    % xlbl = 'last lick';

    for jj = 1:size(injWin,1)
        pos = a + (jj - 1) * length(comb); 
        sp(jj,a) = subplot(size(injWin,1), length(comb), pos); hold on; axis square
        for ii = 1:length(ev)
            thisEv = ev{ii};
            thisEv = thisEv(thisEv >= injWin(jj,1) & thisEv <= injWin(jj,2));
            [sta, time] = getSTA(fp, thisEv, Fs, [-1 2]);
            base = getSTA(fp, thisEv, Fs, [-2 -1]);
            sta = sta - mean(base, 1, 'omitnan');
            shadederrbar(time, mean(sta, 2, 'omitnan'), SEM(sta, 2), clr{ii});
        end
        xlabel(sprintf('time to %s (s)',xlbl));
        xline(0,'--k','LineWidth',2);
        ylabel(sprintf('%s (dF/F)', fpLbl)); 
        title(sprintf('%s: %s', comb(a).mouse, fpLbl), 'Interpreter', 'none');
        hold off;
    end
    linkaxes(sp(:,a), 'y');
end
subplot(size(injWin,1), length(comb), 1); legend(lbl,'location','best');