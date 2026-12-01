#import <UIKit/UIKit.h>

@interface MoonlitMenu : NSObject
@property (nonatomic, strong) UIButton *floatingButton;
@property (nonatomic, strong) UIView *menuView;
@property (nonatomic, strong) UIView *espBox;
@property (nonatomic, assign) BOOL isMenuOpen;
@end

@implementation MoonlitMenu

+ (instancetype)sharedInstance {
    static MoonlitMenu *instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        instance = [[MoonlitMenu alloc] init];
    });
    return instance;
}

- (void)setupUI {
    UIWindow *keyWindow = nil;
    for (UIWindowScene *scene in [UIApplication sharedApplication].connectedScenes) {
        if (scene.activationState == UISceneActivationStateForegroundActive) {
            for (UIWindow *window in scene.windows) {
                if (window.isKeyWindow) {
                    keyWindow = window;
                    break;
                }
            }
        }
    }
    if (!keyWindow) return;

    // 1. Setup Fake ESP Red Box in the middle of the screen
    CGFloat boxWidth = 100.0;
    CGFloat boxHeight = 160.0;
    self.espBox = [[UIView alloc] initWithFrame:CGRectMake((keyWindow.bounds.size.width - boxWidth) / 2.0,
                                                           (keyWindow.bounds.size.height - boxHeight) / 2.0,
                                                           boxWidth,
                                                           boxHeight)];
    self.espBox.layer.borderColor = [UIColor redColor].CGColor;
    self.espBox.layer.borderWidth = 2.0;
    self.espBox.backgroundColor = [UIColor clearColor];
    self.espBox.userInteractionEnabled = NO;
    self.espBox.hidden = YES;
    [keyWindow addSubview:self.espBox];

    // 2. Setup Draggable Floating Button
    self.floatingButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.floatingButton.frame = CGRectMake(30, 100, 50, 50);
    self.floatingButton.backgroundColor = [UIColor colorWithRed:0.08 green:0.08 blue:0.12 alpha:0.9];
    self.floatingButton.layer.cornerRadius = 25.0;
    self.floatingButton.layer.borderColor = [UIColor systemPurpleColor].CGColor;
    self.floatingButton.layer.borderWidth = 2.0;
    [self.floatingButton setTitle:@"🌙" forState:UIControlStateNormal];
    [self.floatingButton addTarget:self action:@selector(toggleMenu) forControlEvents:UIControlEventTouchUpInside];

    UIPanGestureRecognizer *btnPan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleDrag:)];
    [self.floatingButton addGestureRecognizer:btnPan];
    [keyWindow addSubview:self.floatingButton];

    // 3. Setup Draggable Moonlit Menu
    CGFloat menuWidth = 260.0;
    CGFloat menuHeight = 360.0;
    self.menuView = [[UIView alloc] initWithFrame:CGRectMake((keyWindow.bounds.size.width - menuWidth) / 2.0,
                                                             (keyWindow.bounds.size.height - menuHeight) / 2.0,
                                                             menuWidth,
                                                             menuHeight)];
    self.menuView.backgroundColor = [UIColor colorWithRed:0.07 green:0.07 blue:0.10 alpha:0.95];
    self.menuView.layer.cornerRadius = 16.0;
    self.menuView.layer.borderColor = [UIColor systemPurpleColor].CGColor;
    self.menuView.layer.borderWidth = 1.5;
    self.menuView.hidden = YES;
    self.menuView.alpha = 0.0;

    UIPanGestureRecognizer *menuPan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(handleDrag:)];
    [self.menuView addGestureRecognizer:menuPan];

    // Title Label
    UILabel *titleLabel = [[UILabel alloc] initWithFrame:CGRectMake(0, 12, menuWidth, 30)];
    titleLabel.text = @"MOONLIT";
    titleLabel.textColor = [UIColor whiteColor];
    titleLabel.font = [UIFont boldSystemFontOfSize:18];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [self.menuView addSubview:titleLabel];

    // Feature Toggles
    NSArray *features = @[
        @"Aim Assist",
        @"ESP",
        @"Wallbang",
        @"No Recoil",
        @"Instant Reload",
        @"Infinite Ammo",
        @"Cover Whole Map With Builds"
    ];

    CGFloat startY = 50.0;
    for (NSInteger i = 0; i < features.count; i++) {
        UIView *row = [[UIView alloc] initWithFrame:CGRectMake(15, startY + (i * 42), menuWidth - 30, 36)];

        UILabel *label = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, menuWidth - 90, 36)];
        label.text = features[i];
        label.textColor = [UIColor lightGrayColor];
        label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
        label.adjustsFontSizeToFitWidth = YES;
        [row addSubview:label];

        UISwitch *toggle = [[UISwitch alloc] initWithFrame:CGRectMake(menuWidth - 82, 2.5, 51, 31)];
        toggle.onTintColor = [UIColor systemPurpleColor];
        toggle.tag = i;
        [toggle addTarget:self action:@selector(switchToggled:) forControlEvents:UIControlEventValueChanged];
        [row addSubview:toggle];

        [self.menuView addSubview:row];
    }

    [keyWindow addSubview:self.menuView];
}

- (void)toggleMenu {
    self.isMenuOpen = !self.isMenuOpen;
    if (self.isMenuOpen) {
        self.menuView.hidden = NO;
        [UIView animateWithDuration:0.2 animations:^{
            self.menuView.alpha = 1.0;
        }];
    } else {
        [UIView animateWithDuration:0.2 animations:^{
            self.menuView.alpha = 0.0;
        } completion:^(BOOL finished) {
            self.menuView.hidden = YES;
        }];
    }
}

- (void)switchToggled:(UISwitch *)sender {
    if (sender.tag == 1) {
        self.espBox.hidden = !sender.isOn;
    }
}

- (void)handleDrag:(UIPanGestureRecognizer *)gesture {
    UIView *targetView = gesture.view;
    CGPoint translation = [gesture translationInView:targetView.superview];
    targetView.center = CGPointMake(targetView.center.x + translation.x, targetView.center.y + translation.y);
    [gesture setTranslation:CGPointZero inView:targetView.superview];
}

@end

static void __attribute__((constructor)) initializeMoonlit(void) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.0 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [[MoonlitMenu sharedInstance] setupUI];
    });
}
