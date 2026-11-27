import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../data/app_store.dart';
import '../data/mock.dart';
import '../theme/colors.dart';
import '../widgets/app_scope.dart';
import '../widgets/management/management_common.dart';
import '../widgets/tappable.dart';
import '../widgets/toast.dart';

/// Settings: account, plan, communication, features and appearance. The
/// account, plan and sign-in pages open inside this screen, as in the design.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  /// null for the root page, otherwise the sub-page title.
  String? _detail;

  void _back() {
    if (_detail != null) {
      setState(() => _detail = null);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ManagementHeader(title: _detail ?? 'Settings', onBack: _back),
            Expanded(child: _body(context)),
          ],
        ),
      ),
    );
  }

  Widget _body(BuildContext context) {
    final store = AppScope.of(context);
    return switch (_detail) {
      'Account' => _AccountPage(
        store: store,
        onLoggedOut: () => setState(() => _detail = null),
      ),
      'Create account' => _AuthPage(
        creating: true,
        onDone: () => setState(() => _detail = null),
      ),
      'Log in' => _AuthPage(
        creating: false,
        onDone: () => setState(() => _detail = null),
      ),
      'Plan' => _PlanPage(store: store),
      'Sign language' => _SignLanguagePage(store: store),
      _ => _RootPage(
        store: store,
        onOpen: (detail) => setState(() => _detail = detail),
      ),
    };
  }
}

const EdgeInsets _pagePadding = EdgeInsets.fromLTRB(16, 14, 16, 24);

class _RootPage extends StatelessWidget {
  const _RootPage({required this.store, required this.onOpen});

  final AppStore store;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final free = store.plan == 'Free';
    return ListView(
      padding: _pagePadding,
      children: [
        const SectionTitle('Account'),
        if (store.hasAccount)
          RowCard(
            children: [
              RowButton(
                icon: Symbols.person,
                title: store.accountName,
                subtitle: 'Name, voice, email and password',
                onTap: () => onOpen('Account'),
              ),
            ],
          )
        else
          _GuestAccountCard(
            onCreate: () => onOpen('Create account'),
            onLogIn: () => onOpen('Log in'),
          ),
        const SizedBox(height: 22),
        const SectionTitle('Plan'),
        _PlanSummary(
          plan: store.plan,
          onTap: () => onOpen('Plan'),
          buttonLabel: free ? 'Upgrade to Plus' : 'View plan',
        ),
        const SizedBox(height: 22),
        const SectionTitle('Communication'),
        RowCard(
          children: [
            const _DisabledRow(
              icon: Symbols.language,
              title: 'Language',
              subtitle: 'Coming soon',
            ),
            const RowDivider(),
            RowButton(
              icon: Symbols.sign_language,
              title: 'Sign language',
              subtitle: store.signLanguage,
              onTap: () => onOpen('Sign language'),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const SectionTitle('Features'),
        RowCard(
          children: [
            _FeatureRow(
              icon: Symbols.bolt,
              tint: WisaalColors.greenLight,
              title: 'Quick statements',
              subtitle: 'Show the button and the drawer',
              trailing: SettingsToggle(
                value: store.quickEnabled,
                label:
                    '${store.quickEnabled ? 'Disable' : 'Enable'} Quick statements',
                onChanged: () => store.setQuickEnabled(!store.quickEnabled),
              ),
            ),
            const RowDivider(),
            _FeatureRow(
              icon: Symbols.auto_awesome,
              tint: WisaalColors.greenIconTile,
              title: 'AI quick statements',
              subtitle: free
                  ? 'Unavailable on the Free plan'
                  : 'Unlimited suggestions from the conversation',
              dimmed: free,
              trailing: free
                  ? const _UnavailableBadge()
                  : SettingsToggle(
                      value: store.suggestionsEnabled,
                      label:
                          '${store.suggestionsEnabled ? 'Disable' : 'Enable'} AI quick statements',
                      onChanged: () => store.setSuggestionsEnabled(
                        !store.suggestionsEnabled,
                      ),
                    ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        const SectionTitle('Appearance'),
        _AppearanceControl(store: store),
      ],
    );
  }
}

class _GuestAccountCard extends StatelessWidget {
  const _GuestAccountCard({required this.onCreate, required this.onLogIn});

  final VoidCallback onCreate;
  final VoidCallback onLogIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WisaalColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: WisaalColors.greenLight,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Symbols.person,
              size: 20,
              color: WisaalColors.greenSoftText,
            ),
          ),
          const Text(
            'No account',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 3),
          const Text(
            'An account is only needed for a subscription.',
            style: TextStyle(color: WisaalColors.textCardMuted, fontSize: 12),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _SolidButton(
                  label: 'Create account',
                  color: WisaalColors.green,
                  textColor: WisaalColors.white,
                  onTap: onCreate,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SolidButton(
                  label: 'Log in',
                  color: WisaalColors.greenGuest,
                  textColor: WisaalColors.greenSoftText,
                  onTap: onLogIn,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlanSummary extends StatelessWidget {
  const _PlanSummary({
    required this.plan,
    required this.onTap,
    required this.buttonLabel,
  });

  final String plan;
  final VoidCallback onTap;
  final String buttonLabel;

  @override
  Widget build(BuildContext context) {
    return _PlanCard(
      plan: plan,
      body: plan == 'Free'
          ? 'AI suggestions unavailable'
          : 'Unlimited AI suggestions · No limit',
      action: _CardButton(label: buttonLabel, onTap: onTap),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.body,
    required this.action,
    this.large = false,
  });

  final String plan;
  final String body;
  final Widget action;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(top: large ? 8 : 0),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: WisaalColors.ink,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            large ? 'CURRENT PLAN' : 'PLAN',
            style: const TextStyle(
              color: WisaalColors.textLight,
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            plan,
            style: const TextStyle(
              color: WisaalColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            body,
            style: const TextStyle(
              color: WisaalColors.textPlanBody,
              fontSize: 13,
            ),
          ),
          action,
        ],
      ),
    );
  }
}

class _CardButton extends StatelessWidget {
  const _CardButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: Tappable(
          label: label,
          color: WisaalColors.greenLight,
          radius: BorderRadius.circular(12),
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: WisaalColors.inkSheetItem,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DisabledRow extends StatelessWidget {
  const _DisabledRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.52,
      child: Container(
        constraints: const BoxConstraints(minHeight: 72),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: WisaalColors.greenLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 20,
                fill: 1,
                color: WisaalColors.inkPrimary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: WisaalColors.textSmall,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const _UnavailableBadge(),
          ],
        ),
      ),
    );
  }
}

class _UnavailableBadge extends StatelessWidget {
  const _UnavailableBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: WisaalColors.disabledBadge,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text(
        'Unavailable',
        style: TextStyle(
          color: WisaalColors.textBadge,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.tint,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.dimmed = false,
  });

  final IconData icon;
  final Color tint;
  final String title;
  final String subtitle;
  final Widget trailing;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: dimmed ? 0.52 : 1,
      child: Container(
        constraints: const BoxConstraints(minHeight: 84),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                size: 24,
                fill: 1,
                color: WisaalColors.inkSheetIcon,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: WisaalColors.textMuted,
                      fontSize: 13,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            trailing,
          ],
        ),
      ),
    );
  }
}

class _AppearanceControl extends StatelessWidget {
  const _AppearanceControl({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    const options = ['Light', 'Dark', 'System'];
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: WisaalColors.surfaceMuted,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          for (final (index, option) in options.indexed) ...[
            if (index > 0) const SizedBox(width: 6),
            Expanded(
              child: _AppearanceOption(
                label: option,
                icon: switch (option) {
                  'Light' => Symbols.light_mode,
                  'Dark' => Symbols.dark_mode,
                  _ => Symbols.devices,
                },
                selected: store.appearance == option,
                onTap: () => store.setAppearance(option),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AppearanceOption extends StatelessWidget {
  const _AppearanceOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      label: label,
      color: selected ? WisaalColors.green : null,
      radius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 20,
              color: selected
                  ? WisaalColors.white
                  : WisaalColors.textAppearance,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? WisaalColors.white
                    : WisaalColors.textAppearance,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SolidButton extends StatelessWidget {
  const _SolidButton({
    required this.label,
    required this.color,
    required this.textColor,
    required this.onTap,
  });

  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      child: Tappable(
        label: label,
        color: color,
        radius: BorderRadius.circular(12),
        onTap: onTap,
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}

class _AccountPage extends StatelessWidget {
  const _AccountPage({required this.store, required this.onLoggedOut});

  final AppStore store;
  final VoidCallback onLoggedOut;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: _pagePadding,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(4, 2, 4, 16),
          child: Text(
            'Your account is only required for managing a WESAL subscription.',
            style: TextStyle(
              color: WisaalColors.textSecondary,
              fontSize: 13,
              height: 1.45,
            ),
          ),
        ),
        RowCard(
          children: [
            RowButton(
              icon: Symbols.badge,
              title: 'Name',
              subtitle: store.accountName,
              onTap: () => showWisaalToast(context, 'Name editing opened'),
            ),
            const RowDivider(),
            RowButton(
              icon: Symbols.record_voice_over,
              title: 'Gender',
              subtitle: 'Male · Sets the text-to-speech voice',
              onTap: () => showWisaalToast(context, 'Voice settings opened'),
            ),
            const RowDivider(),
            RowButton(
              icon: Symbols.mail,
              title: 'Email',
              subtitle: 'omar@example.com',
              onTap: () => showWisaalToast(context, 'Email editing opened'),
            ),
            const RowDivider(),
            RowButton(
              icon: Symbols.lock,
              title: 'Password',
              subtitle: '••••••••',
              onTap: () => showWisaalToast(context, 'Password editing opened'),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(top: 14),
          child: SizedBox(
            height: 48,
            child: Tappable(
              label: 'Log out',
              color: WisaalColors.surfaceMuted,
              radius: BorderRadius.circular(13),
              onTap: () {
                store.setAccount(signedIn: false);
                onLoggedOut();
              },
              child: const Center(
                child: Text(
                  'Log out',
                  style: TextStyle(
                    color: WisaalColors.danger,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthPage extends StatefulWidget {
  const _AuthPage({required this.creating, required this.onDone});

  final bool creating;
  final VoidCallback onDone;

  @override
  State<_AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<_AuthPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(
    text: 'Omar Khaled',
  );
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final store = AppScope.of(context);
    store.setAccount(
      signedIn: true,
      name: widget.creating ? _name.text.trim() : null,
    );
    showWisaalToast(context, widget.creating ? 'Account created' : 'Logged in');
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final creating = widget.creating;
    return ListView(
      padding: _pagePadding,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 22),
          child: Column(
            children: [
              Container(
                width: 58,
                height: 58,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: WisaalColors.greenLight,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(
                  creating ? Symbols.person_add : Symbols.login,
                  size: 24,
                  fill: 1,
                  color: WisaalColors.greenSoftText,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                creating ? 'Create your WESAL account' : 'Welcome back',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                creating
                    ? 'Create an account when you are ready to start a subscription.'
                    : 'Log in to manage your account and subscription.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: WisaalColors.textCardMuted,
                  fontSize: 12,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (creating) ...[
                _AuthField(
                  label: 'Name',
                  controller: _name,
                  autofillHints: const [AutofillHints.name],
                  validator: _required,
                ),
                const SizedBox(height: 12),
              ],
              _AuthField(
                label: 'Email',
                hint: 'you@example.com',
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter your email';
                  }
                  return value.contains('@') ? null : 'Enter a valid email';
                },
              ),
              const SizedBox(height: 12),
              _AuthField(
                label: 'Password',
                hint: 'Enter your password',
                controller: _password,
                obscure: true,
                autofillHints: [
                  creating ? AutofillHints.newPassword : AutofillHints.password,
                ],
                validator: _required,
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 50,
                child: Tappable(
                  label: creating ? 'Create account' : 'Log in',
                  color: WisaalColors.green,
                  radius: BorderRadius.circular(13),
                  onTap: _submit,
                  child: Center(
                    child: Text(
                      creating ? 'Create account' : 'Log in',
                      style: const TextStyle(
                        color: WisaalColors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'This field is required' : null;
}

class _AuthField extends StatelessWidget {
  const _AuthField({
    required this.label,
    required this.controller,
    required this.validator,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.autofillHints,
  });

  final String label;
  final String? hint;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final bool obscure;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: WisaalColors.textLabel,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          autofillHints: autofillHints,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            isDense: true,
            filled: true,
            fillColor: WisaalColors.surfaceMuted,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(13),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _PlanPage extends StatelessWidget {
  const _PlanPage({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    final free = store.plan == 'Free';
    return ListView(
      padding: _pagePadding,
      children: [
        _PlanCard(
          plan: store.plan,
          large: true,
          body: free
              ? 'AI suggestions are unavailable on the Free plan.'
              : 'Unlimited AI suggestions, with no daily limit.',
          action: free
              ? _CardButton(
                  label: 'Upgrade to Plus',
                  onTap: () {
                    store.upgradeToPlus();
                    showWisaalToast(context, 'Upgraded to WESAL Plus');
                  },
                )
              : Container(
                  margin: const EdgeInsets.only(top: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0x26C8E1AD),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Symbols.all_inclusive,
                        size: 20,
                        color: WisaalColors.greenLight,
                      ),
                      SizedBox(width: 7),
                      Text(
                        'Unlimited',
                        style: TextStyle(
                          color: WisaalColors.greenLight,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }
}

class _SignLanguagePage extends StatelessWidget {
  const _SignLanguagePage({required this.store});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: _pagePadding,
      children: [
        RowCard(
          children: [
            for (final (index, option) in signLanguages.indexed) ...[
              if (index > 0) const RowDivider(),
              _ChoiceRow(
                label: option,
                selected: store.signLanguage == option,
                onTap: () => store.setSignLanguage(option),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tappable(
      label: label,
      radius: BorderRadius.zero,
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 58),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: selected
                      ? WisaalColors.green
                      : WisaalColors.inkPrimary,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ),
            if (selected)
              const Icon(Symbols.check, size: 20, color: WisaalColors.green),
          ],
        ),
      ),
    );
  }
}
